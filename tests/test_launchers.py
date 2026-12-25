"""Offline launcher regression tests. No real CLI, key, profile, or network needed."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
BASH = shutil.which("bash")
if os.name == "nt" and shutil.which("git"):
    bundled = Path(shutil.which("git")).resolve().parents[1] / "bin/bash.exe"
    if bundled.exists():
        BASH = str(bundled)
PS = shutil.which("pwsh") or shutil.which("powershell")
DUMMY = "fixture-only.123"
DEFAULT = "https://sub2api.wishtoapp.com"
INVALID = (
    ("claude-code", "http://example.org", "demo"),
    ("claude-code", "https://example.org/v1", "demo"),
    ("claude-code", "https://example.org:65536", "demo"),
    ("claude-code", "https://name@example.org", "demo"),
    ("codex", "https://example.org/v1?name=value", "demo"),
    ("codex", "https://example.org/v1", "not a model"),
)
BASH_STUB = """#!/usr/bin/env bash
set -eu
[[ "$*" != *fixture-only* ]]
if [[ "$0" == */claude ]]; then
    [[ $ANTHROPIC_BASE_URL == "$EXPECTED" && $ANTHROPIC_AUTH_TOKEN == fixture-only.123 ]]
    [[ -z ${ANTHROPIC_API_KEY:-} ]]
else
    [[ $WISHTOAPP_API_KEY == fixture-only.123 && $1 == -m && $2 == demo ]]
    [[ "$*" == *"base_url='$EXPECTED'"* && "$*" == *"env_key='WISHTOAPP_API_KEY'"* ]]
fi
printf 'stub-ok\\n'
"""
PS_STUB = """
$line = $args -join ' '
if ($line.Contains('fixture-only')) { throw 'key in argv' }
if ($MyInvocation.MyCommand.Name -eq 'claude.ps1') {
    if ($env:ANTHROPIC_BASE_URL -cne $env:EXPECTED -or
        $env:ANTHROPIC_AUTH_TOKEN -cne 'fixture-only.123' -or
        $env:ANTHROPIC_API_KEY) { throw 'wrong Claude settings' }
} else {
    if ($env:WISHTOAPP_API_KEY -cne 'fixture-only.123' -or
        $args[0] -cne '-m' -or $args[1] -cne 'demo' -or
        !$line.Contains("base_url='$env:EXPECTED'") -or
        !$line.Contains("env_key='WISHTOAPP_API_KEY'")) { throw 'wrong Codex settings' }
}
Write-Output 'stub-ok'
"""
PS_RUN = """
$ErrorActionPreference = 'Stop'
function Read-Host([string]$Prompt, [switch]$AsSecureString) {
    if ($AsSecureString) {
        Write-Host 'prompt-key'
        return ConvertTo-SecureString $env:TEST_INPUT -AsPlainText -Force
    }
    return $env:ANSWER
}
if ($env:TOOL -eq 'codex') {
    & ./scripts/setup-codex.ps1 -BaseUrl $env:BASE_URL -Model $env:MODEL
} else {
    & ./scripts/setup-claude-code.ps1 -BaseUrl $env:BASE_URL
}
foreach ($name in 'ANTHROPIC_BASE_URL','ANTHROPIC_API_KEY','ANTHROPIC_AUTH_TOKEN','WISHTOAPP_API_KEY') {
    if ([Environment]::GetEnvironmentVariable($name) -ne 'prior') { throw 'environment not restored' }
}
"""


class Launchers(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.home = Path(folder.name)
        (self.home / ".codex").mkdir()
        for name in [".bashrc", ".zshrc", ".codex/config.toml"]:
            (self.home / name).write_text("unchanged\n", encoding="utf8")
        for name in ("claude", "codex"):
            f = self.home / name
            f.write_bytes(BASH_STUB.encode())
            f.chmod(0o700)
            f.with_suffix(".ps1").write_bytes(PS_STUB.encode())
        (self.home / "run.ps1").write_bytes(PS_RUN.encode())
        self.files = self.snapshot()

    def snapshot(self):
        # PowerShell itself may create a startup cache under AppData.
        files = list(self.home.iterdir()) + list((self.home / ".codex").rglob("*"))
        return {f.relative_to(self.home): f.read_bytes() for f in files if f.is_file()}

    def run_case(self, runtime, tool, url, model="demo", key=DUMMY, answer="YES", ok=True):
        env = {k: os.environ[k] for k in ("SYSTEMROOT", "COMSPEC", "PATHEXT", "TEMP", "TMP")
               if k in os.environ}
        env.update(HOME=str(self.home), USERPROFILE=str(self.home), BASE_URL=url, MODEL=model,
                   ANTHROPIC_BASE_URL="prior", ANTHROPIC_AUTH_TOKEN="prior",
                   ANTHROPIC_API_KEY="prior", WISHTOAPP_API_KEY="prior", EXPECTED=url.rstrip("/"))
        if runtime == "bash":
            env["PATH"] = str(self.home) + os.pathsep + os.path.dirname(BASH)
            if os.name != "nt":
                env["PATH"] += ":/bin:/usr/bin"
            args = [BASH, "--noprofile", "--norc", "scripts/setup-" + tool + ".sh"]
            custom = url.rstrip("/") != DEFAULT + ("/v1" if tool == "codex" else "")
            stdin = ((answer + "\n") if custom else "") + key + "\n"
        else:
            env.update(PATH=str(self.home), TOOL=tool, TEST_INPUT=key, ANSWER=answer)
            args = [PS, "-NoProfile", "-NonInteractive", "-File", str(self.home / "run.ps1")]
            stdin = ""
        p = subprocess.run(args, input=stdin.encode(), env=env, cwd=ROOT,
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=20)
        output = p.stdout.decode("utf8", "replace")
        self.assertNotIn(DUMMY, output)
        self.assertEqual(ok, p.returncode == 0, output)
        self.assertEqual(ok, "stub-ok" in output, output)
        self.assertEqual(self.files, self.snapshot())
        return output

    def check_cases(self, runtime):
        self.run_case(runtime, "claude-code", DEFAULT)
        self.run_case(runtime, "codex", DEFAULT + "/v1")
        self.run_case(runtime, "codex", "https://example.org:8080/v1/")
        self.run_case(runtime, "claude-code", DEFAULT, key="", ok=False)
        self.run_case(runtime, "codex", DEFAULT + "/v1", key="not a key", ok=False)
        out = self.run_case(runtime, "claude-code", "https://example.org", answer="NO", ok=False)
        self.assertNotIn("prompt-key", out)
        self.assertNotIn("API key (hidden", out)
        for tool, url, model in INVALID:
            with self.subTest(tool=tool, url=url, model=model):
                out = self.run_case(runtime, tool, url, model=model, ok=False)
                self.assertNotIn("prompt-key", out)
                self.assertNotIn("API key (hidden", out)

    @unittest.skipUnless(BASH, "Bash not installed")
    def test_bash(self):
        self.check_cases("bash")

    @unittest.skipUnless(PS, "PowerShell not installed")
    def test_powershell(self):
        self.check_cases("powershell")


if __name__ == "__main__":
    unittest.main()
