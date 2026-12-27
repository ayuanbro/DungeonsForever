"""Check this skin branch. Optional --client compares its nine addon folders with an installed copy."""
import argparse
import hashlib
from pathlib import Path
import re
import subprocess

from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parents[1]
BASE = "b4d64008c55567f2903c4109f881c2c406f39364"  # DungeonsForever 2.2.87
SKIN = "DungeonsForever/Core/ForeverSkin.lua"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def validate_addons():
    vm = LuaRuntime()
    compile_lua = vm.eval("function(s, name) local fn, err=loadstring(s, name); return fn~=nil,err end")
    files = sorted(ROOT.glob("DungeonsForever*/**/*.lua"))
    assert files
    for f in files:
        ok, error = compile_lua(f.read_bytes().removeprefix(b"\xef\xbb\xbf"), "@" + f.name)
        assert ok, (f, error)
    print("Lua 5.1 compilation OK", len(files))
    toc = (ROOT / "DungeonsForever/DungeonsForever.toc").read_text(encoding="utf-8-sig").splitlines()
    order = [toc.index("Core\\" + module + ".lua") for module in ("Core", "ForeverSkin", "Hui", "MainFrame", "SettingsUI")]
    assert order == sorted(order) and toc.count(r"Core\ForeverSkin.lua") == 1
    assert not any("polestar" in line.lower() for line in toc)
    assert "## SavedVariables: DungeonsForeverDB" in toc
    source = (ROOT / SKIN).read_text(encoding="utf8")
    assert "if not ns.IsForever then return end" in source
    assert 'RegisterEvent("PLAYER_REGEN_ENABLED")' in source
    assert not re.search(r'OnUpdate|C_Timer|EnumerateFrames|LoadAddOn|SetCVar', source)
    search = (ROOT / "DungeonsForeverSearch/Core/SearchBar.lua").read_text(encoding="utf8")
    assert set(re.findall(r'bar:RegisterEvent\("([^"]+)"\)', search)) == {"UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED"}
    assert not re.search(r'OnUpdate|C_Timer|SetCVar', search)
    for line in source.splitlines():
        if ":SetGradient(" in line:
            assert re.search(r':SetGradient\("(HORIZONTAL|VERTICAL)",[Cc]reateColor\([^)]+\),[Cc]reateColor\([^)]+\)\)', line), line
    changes = git("diff", "--no-color", "-U0", BASE, "--", "*.lua", ":(exclude)" + SKIN).decode()
    lines = [line[1:] for line in changes.splitlines() if line.startswith("+") and not line.startswith("+++")]
    lines.extend(source.splitlines())
    count = 0
    for line in lines:
        for match in re.finditer(r'\b(CreateFrame|CreateTexture|CreateLine|SetPoint|SetAtlas|SetSize|SetTextInsets|SetStartPoint|SetEndPoint|SetShadowColor|SetShadowOffset|SetFont|SetDrawLayer|SetWordWrap|SetWidth|SetHeight|SetNonSpaceWrap|GetUnboundedStringWidth|IsTruncated|GetStringHeight|GetStringWidth|GetVerticalScrollRange|GetVerticalScroll|IsVisible|IsShown|ClearAllPoints|SetShown|SetAlpha|SetVerticalScroll)\(([^()]*)\)', line):
            name, params = match.groups()
            args = [arg.strip() for arg in params.split(",")]
            count += 1
            if name in ("CreateTexture", "CreateLine"):
                assert len(args) <= 4 and (len(args) < 3 or args[2] == "nil"), line
            elif name == "CreateFrame":
                assert len(args) <= 4 and args[0] in ('"Button"', '"Frame"', '"Slider"'), line
            elif name == "SetPoint":
                assert len(args) in (1, 3, 5), line
                if len(args) == 5:
                    assert re.match(r'^("[A-Z]+"|line\[[12]\]|endPt\.\.)', args[2]), line
                if len(args) == 3 and not re.fullmatch(r'(?:endPt\.\.)?"[A-Z]+"', args[2]):
                    assert args[0] == '"CENTER"' and args[1] in ("-8", "0") and args[2] == "-1", line
            elif name in ("SetStartPoint", "SetEndPoint"):
                assert len(args) == 4 and args[0] == "pos[1]" and args[1] == "f", line
            elif name in ("GetUnboundedStringWidth", "IsTruncated", "GetStringHeight", "GetStringWidth",
                          "GetVerticalScrollRange", "GetVerticalScroll", "IsVisible", "IsShown", "ClearAllPoints"):
                assert not params.strip(), line
            elif name in ("SetWordWrap", "SetWidth", "SetHeight", "SetNonSpaceWrap",
                          "SetShown", "SetAlpha", "SetVerticalScroll"):
                assert len(args) == 1 and args[0], line
            elif name == "SetFont":
                assert len(args) == 3, line
            elif name == "SetDrawLayer":
                assert len(args) in (1, 2), line
            elif name == "SetAtlas":
                assert len(args) == 2 and args[1] == "false", line
            else:
                assert len(args) == (4 if name in ("SetTextInsets", "SetShadowColor") else 2), line
    assert count > 40
    print("TOC, client gating and UI argument checks OK", count)


def compare_installed(folder):
    modules = sorted(p.name for p in ROOT.glob("DungeonsForever*") if (p / (p.name + ".toc")).is_file())
    assert len(modules) == 9, modules
    tracked = git("ls-files", "-z", "--", *modules).decode("utf8").split("\0")
    changed = []
    for rel in filter(None, tracked):
        target = folder / rel
        if not target.is_file():
            changed.append(rel)
            continue
        a, b = (ROOT / rel).read_bytes(), target.read_bytes()
        if target.suffix.lower() in {".lua", ".toc", ".xml", ".txt"}:
            a, b = a.replace(b"\r\n", b"\n"), b.replace(b"\r\n", b"\n")
        if hashlib.sha256(a).digest() != hashlib.sha256(b).digest():
            changed.append(rel)
    assert not changed, ("missing or different files", changed)
    print("Installed addon files match the checkout", len(modules), "folders", len(tracked) - 1, "files")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--client", type=Path)
    options = parser.parse_args()
    validate_addons()
    if options.client:
        compare_installed(options.client)
