"""Offline bootstrap boundary tests. No network or real workspace writes."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
import zipfile

KIT=Path(__file__).resolve().parents[2]
PS=str(Path(os.environ["SystemRoot"])/"System32/WindowsPowerShell/v1.0/powershell.exe")
PARENT=None
REQUIRED=("setup.ps1","deploy/validation.ps1","deploy/plan.ps1","deploy/wizard.ps1",
          "deploy/resources.json","LICENSE","README.md")

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()

class BootstrapTests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory(prefix="aek-boot-",dir=PARENT)
        self.addCleanup(self.temp.cleanup)
        self.base=Path(self.temp.name)
        self.stage=self.base/"staging"
        self.stage.mkdir()
        self.archive=self.base/"kit.zip"

    def fixture(self, extras=(), omit=(), complete=False):
        with zipfile.ZipFile(self.archive,"w",compression=zipfile.ZIP_DEFLATED) as z:
            files=list(REQUIRED)
            if complete:
                files+=["AUTHORS.md","docs/engineering-standard.md","docs/ru/engineering-standard.md"]
                for prefix in ("templates","templates/ru"):
                    files += [prefix+"/"+n for n in ("task.md","review.md","adr.md")]
                    files += [prefix+"/project/"+n for n in ("README.md","AGENTS.md","plan.md","CHANGELOG.md",".gitignore")]
            for rel in sorted(files):
                if rel not in omit:
                    z.writestr("AEKit/"+rel,(KIT/rel).read_bytes())
            for name,data in extras:
                z.writestr(name,data)
        return self.archive

    def run_boot(self, archive=None, expected=None, launch=False, stdin=None, ok=True, parent=None):
        archive=archive or self.archive
        cmd=[PS,"-NoProfile","-File",str(KIT/"bootstrap.ps1"),"-ArchivePath",str(archive),
             "-Sha256",expected or sha(archive),"-StagingParent",str(parent or self.stage)]
        if launch:
            cmd.append("-Launch")
        else:
            cmd.insert(2,"-NonInteractive")
        p=subprocess.run(cmd,input=stdin,capture_output=True,timeout=60)
        out=p.stdout.decode("utf-8","replace")
        err=p.stderr.decode("utf-8","replace")
        if ok:
            self.assertEqual(p.returncode,0,out[-1200:]+err[-500:])
        else:
            self.assertNotEqual(p.returncode,0,out[-1200:]+err[-500:])
            self.assertIn("BLOCKED_OR_PARTIAL",out)
        return out

    def assert_empty(self):
        self.assertEqual(list(self.stage.iterdir()),[])

    def test_exact_package_readback(self):
        self.fixture(complete=True)
        r=json.loads(self.run_boot())
        self.assertEqual(r["result"],"PASS_VERIFIED_PREPARED")
        self.assertFalse(r["launched"])
        stage=Path(r["staging"])
        self.assertEqual(stage.parent,self.stage)
        with zipfile.ZipFile(self.archive) as z:
            actual={p.relative_to(stage).as_posix():p.read_bytes() for p in stage.rglob("*") if p.is_file()}
            expected={n:z.read(n) for n in z.namelist()}
        self.assertEqual(actual,expected)

    def test_wrong_hash_and_tamper(self):
        self.fixture()
        original=sha(self.archive)
        self.run_boot(expected="0"*64,ok=False)
        self.assert_empty()
        with self.archive.open("ab") as f:
            f.write(b"tamper")
        self.run_boot(expected=original,ok=False)
        self.assert_empty()

    def test_missing_setup_and_bad_zip(self):
        self.fixture(omit=["setup.ps1"])
        self.run_boot(ok=False)
        self.assert_empty()
        self.archive.write_bytes(b"not a zip")
        self.run_boot(ok=False)
        self.assert_empty()

    def test_traversal_and_unsafe_names(self):
        names=["AEKit/../outside.txt","../outside.txt","/AEKit/x","AEKit/C:x",
               "AEKit/a\\..\\x","AEKit/a//b","AEKit/CON.txt","AEKit/LPT9","AEKit/x.",
               "AEKit/x ","AEKit/.git/HEAD","Other/file","AEKit/line\n"]
        for n in names:
            with self.subTest(name=n):
                self.fixture([(n,b"x")])
                self.run_boot(ok=False)
                self.assert_empty()
                self.assertFalse((self.base/"outside.txt").exists())

    def test_duplicate_and_file_parent(self):
        for entries in [[("AEKit/README.MD",b"duplicate")],
                        [("AEKit/dir",b"x"),("AEKit/dir/child",b"y")]]:
            self.fixture(entries)
            self.run_boot(ok=False)
            self.assert_empty()

    def test_symlink_entry(self):
        info=zipfile.ZipInfo("AEKit/link")
        info.create_system=3
        info.external_attr=0o120777<<16
        self.fixture([(info,b"../outside")])
        self.run_boot(ok=False)
        self.assert_empty()

    def test_entry_limit(self):
        self.fixture([(f"AEKit/file{i}.txt",b"x") for i in range(513)])
        self.run_boot(ok=False)
        self.assert_empty()

    def test_expanded_size_limit(self):
        self.fixture()
        with zipfile.ZipFile(self.archive,"a",compression=zipfile.ZIP_DEFLATED) as z:
            with z.open("AEKit/large.txt","w") as f:
                chunk=b"\0"*(1024*1024)
                for _ in range(65):
                    f.write(chunk)
        self.run_boot(ok=False)
        self.assert_empty()

    def test_archive_size_limit(self):
        with self.archive.open("wb") as f:
            f.truncate(16*1024*1024+1)
        self.run_boot(ok=False)
        self.assert_empty()

    def test_existing_stage_never_reused(self):
        self.fixture()
        marker=self.stage/"existing.txt"
        marker.write_bytes(b"keep")
        first=json.loads(self.run_boot())
        second=json.loads(self.run_boot())
        self.assertNotEqual(first["staging"],second["staging"])
        self.assertEqual(marker.read_bytes(),b"keep")

    def test_junction_parent_refused(self):
        self.fixture()
        junction=self.base/"linked"
        quote=lambda p:"'"+str(p).replace("'","''")+"'"
        proc=subprocess.run([PS,"-NoProfile","-NonInteractive","-Command",
                             "New-Item -ItemType Junction -Path "+quote(junction)+" -Target "+quote(self.stage)+" | Out-Null"],
                            capture_output=True,timeout=20)
        if proc.returncode:
            self.skipTest("Junction creation unavailable")
        try:
            self.run_boot(ok=False,parent=junction)
            self.run_boot(ok=False,parent=junction/"child")
            self.assert_empty()
        finally:
            os.rmdir(junction)

    def test_reserved_git_staging(self):
        self.fixture()
        git=self.base/".git"
        git.mkdir()
        (git/"child").mkdir()
        for parent in (git, self.base/".GIT", git/"child"):
            self.run_boot(ok=False,parent=parent)
        self.assertEqual(list(git.iterdir()),[git/"child"])
        self.assertEqual(list((git/"child").iterdir()),[])
        self.assert_empty()

    def test_launch_real_wizard_cancel_and_apply(self):
        self.fixture(complete=True)
        root=self.base/"Workspace"
        prefix="en\n"+str(root)+"\nNew\nminimal\n\nResearch\n\n"
        out=self.run_boot(launch=True,stdin=(prefix+"CANCEL\n").encode())
        self.assertIn("INSTALLER_EXIT_ZERO",out)
        self.assertFalse(root.exists())
        out=self.run_boot(launch=True,stdin=(prefix+"APPLY\n").encode())
        self.assertIn("INSTALLER_EXIT_ZERO",out)
        self.assertIn("PASS_CREATED_SCOPE",out)
        self.assertTrue((root/"Research").is_dir())
        self.assertTrue((root/"Products").is_dir())
        self.assertFalse((root/"Clients").exists())

    def test_root_first_probe_order(self):
        # Exercise the actual guard ASTs with a synthetic low-level metadata probe.
        # No network or filesystem lookup through a real reparse point is needed.
        script=r'''
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$root=[IO.Path]::GetPathRoot($args[0])
$base=[IO.Path]::Combine($root,'AEKitSyntheticProbe')
$stop=[IO.Path]::Combine($base,'link')
$leaf=[IO.Path]::Combine($stop,'leaf')
$cases=@(
    @('deploy\validation.ps1','Get-NodeKind','Read-NodeKind','Resolve-LocalPath'),
    @('bootstrap.ps1','Get-Kind','Read-Kind','Resolve-Local'),
    @('deploy\release-command.template.ps1','Get-StagingKind','Read-StagingKind','Resolve-StagingParent')
)
foreach($case in $cases) {
    & {
        param($case,$kit,$root,$base,$stop,$leaf)
        $t=$null;$e=$null
        $ast=[System.Management.Automation.Language.Parser]::ParseFile((Join-Path $kit $case[0]),[ref]$t,[ref]$e)
        if($e.Count){throw 'Parse failed'}
        foreach($name in @($case[1],$case[3],'Test-DeviceName','Assert-Chain')) {
            $fn=$ast.Find({param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name},$true)
            if($null -ne $fn){. ([scriptblock]::Create($fn.Extent.Text))}
            elseif($name -eq $case[1] -or $name -eq $case[3]){throw 'Guard missing'}
        }
        $guard=$case[1];$resolve=$case[3]
        $script:ProbeCalls=[Collections.Generic.List[string]]::new()
        $script:ProbeStop=$stop
        $script:ProbeLeaf=$leaf
        $body=@'
param([string]$Path)
$script:ProbeCalls.Add($Path)
if($Path -eq $script:ProbeStop){
    switch($script:ProbeMode){
        'Reparse' {throw 'SYNTHETIC_REPARSE'}
        'Missing' {return 'Missing'}
        'File' {return 'File'}
    }
}
if($Path -eq $script:ProbeLeaf){return 'File'}
return 'Directory'
'@
        . ([scriptblock]::Create('function '+$case[2]+' {'+[char]10+$body+[char]10+'}'))
        foreach($mode in @('Reparse','Missing','File','Existing')){
            $script:ProbeCalls.Clear();$script:ProbeMode=$mode
            $blocked=$false;$result=$null
            try{$result=& $guard $leaf}catch{$blocked=$true}
            $expect=@($root,$base,$stop)
            if($mode -eq 'Existing'){$expect+=@($leaf)}
            if(($script:ProbeCalls -join '|') -cne ($expect -join '|')){throw "Incorrect probe order: $guard $mode"}
            if($mode -in @('Reparse','File')){if(-not $blocked){throw 'Expected blocked ancestor'}}
            elseif($mode -eq 'Missing'){if($blocked -or $result -ne 'Missing'){throw 'Expected Missing'}}
            elseif($blocked -or $result -ne 'File'){throw 'Expected existing leaf'}
        }
        foreach($name in @('.git','.GIT','.git\child')){
            $script:ProbeCalls.Clear();$script:ProbeMode='Existing'
            $blocked=$false
            try{[void](& $resolve ([IO.Path]::Combine($base,$name)))}catch{$blocked=$true}
            if(-not $blocked -or $script:ProbeCalls.Count -ne 0){throw "Git segment probed: $resolve"}
        }
        "$guard root-first / stop-at-ancestor / reserved Git: PASS"
    } $case $args[0] $root $base $stop $leaf
}
'PATH_ORDER=PASS'
'''
        helper=self.base/"path-order.ps1"
        helper.write_text(script,encoding="ascii")
        proc=subprocess.run([PS,"-NoProfile","-NonInteractive","-File",str(helper),str(KIT)],
                            capture_output=True,timeout=20)
        self.assertEqual(proc.returncode,0,proc.stdout.decode(errors="replace")+proc.stderr.decode(errors="replace"))
        self.assertIn(b"PATH_ORDER=PASS",proc.stdout)

    def test_redirect_policy(self):
        # Load only the named function AST from the local candidate, not its main program.
        script=r'''
$ErrorActionPreference='Stop'
$t=$null;$e=$null
$ast=[System.Management.Automation.Language.Parser]::ParseFile($args[0],[ref]$t,[ref]$e)
if($e.Count){throw 'Parse failed'}
$fn=$ast.Find({param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Assert-ReleaseUri'},$false)
. ([scriptblock]::Create($fn.Extent.Text))
$p='/vsnetkov/AEKit/releases/download/v0.2.0/AEKit-v0.2.0.zip'
Assert-ReleaseUri ([uri]('https://github.com'+$p)) $p
Assert-ReleaseUri ([uri]'https://release-assets.githubusercontent.com/github-production-release-asset/1/example?synthetic=1') $p
Assert-ReleaseUri ([uri]'https://objects.githubusercontent.com/github-production-release-asset-2e65be/1/example') $p
$bad=@(('http://github.com'+$p),('https://github.com:444'+$p),'https://github.com/other.zip',('https://github.com'+$p+'?x=1'),
 'https://github.com.evil.example/a','https://127.0.0.1/x',('https://user@github.com'+$p),
 'https://release-assets.githubusercontent.com/other','https://objects.githubusercontent.com.evil.example/x')
foreach($v in $bad){
 $blocked=$false
 try{Assert-ReleaseUri ([uri]$v) $p}catch{$blocked=$true}
 if(-not $blocked){throw 'Unexpected URL allowed'}
}
'REDIRECT_POLICY=PASS'
'''
        helper=self.base/"redirect-test.ps1"
        helper.write_text(script,encoding="ascii")
        proc=subprocess.run([PS,"-NoProfile","-NonInteractive","-File",str(helper),str(KIT/"bootstrap.ps1")],
                            capture_output=True,timeout=20)
        self.assertEqual(proc.returncode,0,proc.stdout.decode(errors="replace")+proc.stderr.decode(errors="replace"))
        self.assertIn(b"REDIRECT_POLICY=PASS",proc.stdout)

if __name__=="__main__":
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument("--parent",type=Path)
    parser.add_argument("--powershell")
    args=parser.parse_args()
    if args.parent:
        PARENT=str(args.parent.resolve(strict=True))
    if args.powershell:
        PS=str(Path(args.powershell).resolve(strict=True))
    unittest.main(argv=[__file__],verbosity=2)
