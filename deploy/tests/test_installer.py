"""Windows-only integration tests. Each test owns a fresh synthetic directory."""
import argparse
import hashlib
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

KIT = Path(__file__).resolve().parents[2]
PS = str(Path(os.environ.get("SystemRoot", r"C:\Windows")) / "System32/WindowsPowerShell/v1.0/powershell.exe")
PARENT = None


def snapshot(root):
    return {
        p.relative_to(root).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
        for p in root.rglob("*") if p.is_file()
    }


class InstallerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="aek-test-", dir=PARENT)
        self.base = Path(self.temp.name)
        self.addCleanup(self.temp.cleanup)
        self.root = self.base / "ws"

    def run_setup(self, *args, ok=True, root=None, **kw):
        command = [PS, "-NoProfile", "-NonInteractive", "-File", str(KIT / "setup.ps1"),
                   "-Root", str(root or self.root), "-Json", *args]
        p = subprocess.run(command, capture_output=True, timeout=30, **kw)
        raw = p.stdout.decode("utf-8", "replace")
        try:
            obj = json.loads(raw)
        except ValueError:
            self.fail("Installer did not return JSON; exit=" + str(p.returncode) + "\n" + raw[-1000:]
                      + p.stderr.decode("utf-8", "replace")[-500:])
        if ok:
            self.assertEqual(p.returncode, 0, obj)
        else:
            self.assertNotEqual(p.returncode, 0, obj)
            self.assertIn(obj["result"], ("BLOCKED", "PARTIAL_OR_BLOCKED"))
        return obj

    def cfg(self, **changes):
        config = dict(schema="AEKit.Setup.v1", language="ru", categories=[],
                      customCategories=[], modules=[], customTemplates=[])
        config.update(changes)
        f = self.base / "config.json"
        f.write_text(json.dumps(config, ensure_ascii=False), encoding="utf-8")
        return ["-Config", str(f)]

    def apply(self, args, mode="New"):
        params = ["-Mode", mode, *args]
        plan = self.run_setup(*params)
        report = self.run_setup(*params, "-Apply", "-ExpectedPlanHash", plan["planHash"])
        self.assertEqual(report["result"], "PASS_CREATED_SCOPE")
        self.assertEqual(report["createdCount"], plan["counts"]["create"])
        for entry in report["created"]:
            target = self.root / entry["path"]
            if entry["kind"] == "File":
                self.assertEqual(hashlib.sha256(target.read_bytes()).hexdigest().upper(), entry["sha256"])
            else:
                self.assertTrue(target.is_dir())
        return plan, report

    def test_preview_and_no_overwrite_repeat(self):
        plan = self.run_setup("-Preset", "minimal")
        self.assertFalse(self.root.exists())
        self.assertGreater(plan["counts"]["create"], 0)
        self.run_setup("-Preset", "minimal", "-Apply", ok=False)
        self.assertFalse(self.root.exists())
        _, report = self.apply(["-Preset", "minimal"])
        self.assertTrue((self.root / "Products").is_dir())
        self.assertFalse((self.root / "Media").exists())
        self.assertFalse((self.root / "_Workspace/modules/ProjectBuilder").exists())
        self.assertTrue((self.root / "_Workspace/templates/project/AGENTS.md").is_file())
        prior = snapshot(self.root)
        self.run_setup("-Preset", "minimal", ok=False)
        _, second = self.apply(["-Preset", "minimal"], "Extend")
        self.assertEqual(second["createdCount"], 0)
        self.assertEqual(snapshot(self.root), prior)
        self.assertTrue((self.root / report["configuration"]).is_file())

    def test_custom_categories_and_templates(self):
        content = "# \u0428\u0430\u0431\u043b\u043e\u043d\n\nSynthetic only.\n"
        args = self.cfg(customCategories=["Research", "Internal/Automation"],
                        modules=["CustomTemplates"], customTemplates=[{"name":"research.md","content":content}])
        _, report = self.apply(args)
        self.assertTrue((self.root / "Research").is_dir())
        self.assertTrue((self.root / "Internal/Automation").is_dir())
        self.assertFalse((self.root / "Products").exists())
        self.assertFalse((self.root / "Archive").exists())
        self.assertFalse((self.root / "index.html").exists())
        self.assertEqual((self.root / "_Workspace/templates/custom/research.md").read_text(encoding="utf-8"), content)
        reg = json.loads((self.root / "_Workspace/standards/project-placement.json").read_bytes())
        self.assertEqual(set(reg["TopLevelDirectories"]), {"Research","Internal","_Workspace"})
        self.assertEqual(reg["InternalDirections"], ["Automation"])
        self.assertEqual(reg["ProjectPaths"], {})
        saved = self.root / report["configuration"]
        _, repeat = self.apply(["-Config", str(saved)], "Extend")
        self.assertEqual(repeat["createdCount"], 0)

    def test_full_and_optional_builder(self):
        _, report = self.apply(["-Preset", "full", "-Language", "en"])
        defs = json.loads((KIT / "deploy/resources.json").read_bytes())
        for d in defs["categories"]:
            self.assertTrue((self.root / d).is_dir())
        for m in defs["modules"]:
            self.assertTrue((self.root / "_Workspace/modules" / m / "README.md").is_file())
        builder = self.root / "_Workspace/modules/ProjectBuilder"
        for name in ("index.html","model.js","content.js","zip.js","ui.js","style.css","responsive.css"):
            self.assertEqual((builder / name).read_bytes(), (KIT / "workspace" / name).read_bytes())
        self.assertIn("NOT RUN", (self.root / "index.html").read_text(encoding="utf-8"))
        self.assertEqual(json.loads((self.root / "_Workspace/registry/project-catalog.json").read_bytes())["projects"], [])
        self.assertEqual(report["projectVerification"], "NOT RUN")
        for doc in self.root.rglob("*.md"):
            for link in re.findall(r"\]\(([^)]+)\)",doc.read_text(encoding="utf-8")):
                if link.startswith(("https://","http://","#")):
                    continue
                target=doc.parent / link.split("#",1)[0]
                self.assertTrue(target.exists(),str(doc)+": "+link)

    def test_extend_preserves_existing_project_and_registry(self):
        existing = {
            "README.md":b"owner README", "AGENTS.md":b"owner rules", "index.html":b"owner catalog",
            "_Workspace/standards/project-placement.json":b"owner placement",
            "_Workspace/registry/project-catalog.json":b"owner registry",
            "Products/Existing/repo/.git/HEAD":b"ref: refs/heads/main\n",
            "Products/Existing/repo/src.txt":b"owner project"
        }
        for rel, data in existing.items():
            p = self.root / rel
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_bytes(data)
        args = self.cfg(categories=["Products","Web"],customCategories=["Research"],modules=["ProjectCatalog"])
        _, report = self.apply(args, "Extend")
        for rel, data in existing.items():
            self.assertEqual((self.root / rel).read_bytes(), data)
        self.assertTrue((self.root / "Web").is_dir())
        self.assertTrue((self.root / "Research").is_dir())
        self.assertNotIn("index.html", [e["path"] for e in report["created"]])

    def test_extend_does_not_invent_inventory(self):
        self.root.mkdir()
        (self.root / "Products").mkdir()
        self.apply(self.cfg(categories=["Products"],modules=["ProjectCatalog"]), "Extend")
        self.assertFalse((self.root / "index.html").exists())
        self.assertFalse((self.root / "_Workspace/standards/project-placement.json").exists())
        self.assertFalse((self.root / "_Workspace/registry/project-catalog.json").exists())

    def test_stale_plan_and_conflict(self):
        self.root.mkdir()
        args = ["-Mode","Extend","-Preset","minimal"]
        p = self.run_setup(*args)
        (self.root / "README.md").write_bytes(b"created after preview")
        before = snapshot(self.root)
        self.run_setup(*args,"-Apply","-ExpectedPlanHash",p["planHash"],ok=False)
        self.assertEqual(snapshot(self.root), before)
        self.assertFalse((self.root / "_Workspace").exists())
        (self.root / "Products").write_bytes(b"file instead of directory")
        before = snapshot(self.root)
        self.run_setup(*args,ok=False)
        self.assertEqual(snapshot(self.root), before)

    def test_invalid_configuration_inputs(self):
        for changes in [
            {"schema":"other"}, {"categories":"Products"}, {"categories":["Products","Products"]},
            {"customCategories":["../outside"]}, {"customCategories":["Internal/../../x"]},
            {"customCategories":["CON"]}, {"customCategories":["Research","research"]},
            {"customCategories":["Research\n"]},
            {"customCategories":["Internal/AI"]}, {"customCategories":["Web"]},
            {"modules":["Unknown"]}, {"modules":["CustomTemplates"],"customTemplates":[{"name":"a.ps1","content":"x"}]},
            {"modules":["CustomTemplates"],"customTemplates":[{"name":"CON.md","content":"x"}]},
            {"modules":["CustomTemplates"],"customTemplates":[{"name":"a.md","content":"x"*16385}]},
            {"customTemplates":[{"name":"a.md","content":"x"}]}, {"untrustedCommand":"echo x"}
        ]:
            with self.subTest(changes=list(changes)):
                self.run_setup(*self.cfg(**changes),ok=False)
                self.assertFalse(self.root.exists())

    def test_protected_targets_and_modes(self):
        self.run_setup("-Mode","Extend","-Preset","minimal",ok=False)
        self.run_setup("-Preset","minimal",root=KIT,ok=False)
        self.run_setup("-Preset","minimal",root=Path(os.environ["SystemRoot"]),ok=False)
        self.root.mkdir()
        (self.root / ".git").mkdir()
        self.run_setup("-Mode","Extend","-Preset","minimal",ok=False)
        self.assertFalse((self.root / "_Workspace").exists())

    def test_reserved_git_path_segments(self):
        for name in (".git", ".GIT", ".git/child"):
            with self.subTest(name=name):
                target=self.base/name
                report=self.run_setup("-Preset","minimal",root=target,ok=False)
                self.assertEqual(report["result"],"BLOCKED")
                self.assertFalse(target.exists())
                self.assertFalse((self.base/".git").exists())
        self.assertEqual(list(self.base.iterdir()),[])

    def test_nested_git_and_partial_builder_blocked(self):
        self.root.mkdir()
        b = self.root / "_Workspace/modules/ProjectBuilder"
        b.mkdir(parents=True)
        (b / "README.md").write_bytes(b"existing module")
        before=snapshot(self.root)
        self.run_setup("-Mode","Extend","-Preset","developer",ok=False)
        self.assertEqual(snapshot(self.root),before)
        self.assertFalse((self.root / "Products").exists())
        (self.root / "Products").mkdir()
        (self.root / "Products/.git").mkdir()
        self.run_setup("-Mode","Extend","-Preset","minimal",ok=False)
        self.assertFalse((self.root / "_Workspace/standards").exists())

    def test_saved_config_conflict(self):
        _, r = self.apply(["-Preset","minimal"])
        saved=self.root / r["configuration"]
        saved.write_bytes(b"unexpected content")
        before=snapshot(self.root)
        self.run_setup("-Mode","Extend","-Preset","minimal",ok=False)
        self.assertEqual(snapshot(self.root),before)

    def test_reparse_point_blocked(self):
        self.root.mkdir()
        outside=self.base / "outside"
        outside.mkdir()
        (outside / "sentinel.txt").write_bytes(b"must remain unchanged")
        junction=self.root / "Products"
        quote=lambda p:"'"+str(p).replace("'","''")+"'"
        cmd="New-Item -ItemType Junction -Path "+quote(junction)+" -Target "+quote(outside)+" | Out-Null"
        proc=subprocess.run([PS,"-NoProfile","-NonInteractive","-Command",cmd],capture_output=True,timeout=20)
        if proc.returncode:
            self.skipTest("Junction creation unavailable in this test environment")
        try:
            self.run_setup("-Mode","Extend","-Preset","minimal",ok=False)
            self.run_setup("-Preset","minimal",root=junction/"child",ok=False)
            self.assertFalse((self.root / "_Workspace").exists())
            self.assertEqual(snapshot(outside),{"sentinel.txt":hashlib.sha256(b"must remain unchanged").hexdigest()})
        finally:
            os.rmdir(junction)

    def test_interactive_cancel_and_apply(self):
        command=[PS,"-NoProfile","-File",str(KIT/"setup.ps1")]
        base_input="en\n"+str(self.root)+"\nNew\nminimal\n\nResearch\n\n"
        for answer in ["CANCEL","APPLY"]:
            p=subprocess.run(command,input=(base_input+answer+"\n").encode("utf-8"),capture_output=True,timeout=30)
            self.assertEqual(p.returncode,0,p.stdout.decode("utf-8","replace")[-800:])
            if answer=="CANCEL":
                self.assertFalse(self.root.exists())
            else:
                self.assertTrue((self.root/"Research").is_dir())
                self.assertIn(b"PASS_CREATED_SCOPE",p.stdout)

    def test_cmd_launcher_custom_template(self):
        template = self.base / "personal.md"
        data = "# Synthetic custom template\n"
        template.write_bytes(data.encode("utf-8"))
        cmd = str(Path(os.environ["SystemRoot"]) / "System32/cmd.exe")
        answers = "en\n" + str(self.root) + "\nNew\nminimal\n-\nResearch\n9\n" + str(template) + "\n\nAPPLY\n\n"
        p = subprocess.run([cmd,"/d","/c","setup.cmd"],cwd=KIT,input=answers.encode("utf-8"),
                           capture_output=True,timeout=30)
        self.assertEqual(p.returncode,0,p.stdout.decode("utf-8","replace")[-800:])
        self.assertIn(b"PASS_CREATED_SCOPE",p.stdout)
        self.assertTrue((self.root/"Research").is_dir())
        self.assertFalse((self.root/"Products").exists())
        self.assertEqual((self.root/"_Workspace/templates/custom/personal.md").read_bytes(),data.encode("utf-8"))


if __name__ == "__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--parent", type=Path, help="Existing isolated parent for temporary test fixtures")
    parser.add_argument("--powershell", help="Explicit trusted PowerShell executable for test runs")
    args=parser.parse_args()
    if args.parent:
        PARENT=str(args.parent.resolve(strict=True))
    if args.powershell:
        PS=str(Path(args.powershell).resolve(strict=True))
    if os.name!="nt":
        raise SystemExit("Windows required")
    unittest.main(argv=[__file__],verbosity=2)
