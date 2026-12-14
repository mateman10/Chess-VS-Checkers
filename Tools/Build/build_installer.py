#!/usr/bin/env python3
"""
Chess VS Checkers! - builds Roblox Studio Command Bar installers from src/.

  Build/Installer/INSTALL_ALL.lua      one paste installs everything
  Build/Installer/INSTALL_PART_N.lua   same, split into smaller pieces (if the big one is too long for the Command Bar)

Each installer creates missing folders/scripts and overwrites the Source of existing ones.
"""
import re as _re_v
import os

import os as _os_v
_gc = open(_os_v.path.join(_os_v.path.dirname(_os_v.path.abspath(__file__)), "..", "..", "src", "ReplicatedStorage", "Shared", "Config", "GameConfig.luau"), encoding="utf-8").read()
GAME_VERSION = _re_v.search(r'Version = "([^"]+)"', _gc).group(1)

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SRC = os.path.join(ROOT, "src")
OUT = os.path.join(ROOT, "Build", "Installer")
PART_LIMIT = 35_000
ONLY_ALL = True  # მომხმარებლის თხოვნით: მხოლოდ INSTALL_ALL.lua (ნაწილები და პლაგინი აღარ იქმნება)

SERVICES = {
    "ReplicatedStorage": 'game:GetService("ReplicatedStorage")',
    "ServerScriptService": 'game:GetService("ServerScriptService")',
    "StarterPlayer": 'game:GetService("StarterPlayer")',
}


def collect():
    entries = []
    for dirpath, _, files in os.walk(SRC):
        for f in sorted(files):
            if not f.endswith(".luau"):
                continue
            full = os.path.join(dirpath, f)
            rel = os.path.relpath(full, SRC).replace("\\", "/")
            parts = rel.split("/")
            name = parts[-1]
            if name.endswith(".server.luau"):
                cls, name = "Script", name[: -len(".server.luau")]
            elif name.endswith(".client.luau"):
                cls, name = "LocalScript", name[: -len(".client.luau")]
            else:
                cls, name = "ModuleScript", name[: -len(".luau")]
            with open(full, encoding="utf-8") as fh:
                source = fh.read()
            entries.append((parts[0], parts[1:-1], name, cls, source))
    entries.sort(key=lambda e: (e[0], e[1], e[2]))
    return entries


def long_string(text):
    level = 1
    while ("]" + "=" * level + "]") in text:
        level += 1
    eq = "=" * level
    return "[" + eq + "[\n" + text + "]" + eq + "]"


HEADER = '''--[[
	Chess VS Checkers! — ავტომატური ინსტალაცია ({title})
	როგორ გამოვიყენო:
	  1. Roblox Studio → გახსენი შენი თამაში
	  2. View → ჩართე "Command Bar" და "Output"
	  3. ეს მთლიანი ფაილი: Ctrl+A → Ctrl+C → Command Bar-ში Ctrl+V → Enter
	  4. Output-ში დაიწერება "✅ ... installed" → File → Publish to Roblox
	არსებულ სკრიპტებს ანახლებს, ახლებს ქმნის. შენს სხვა ნივთებს არ ეხება.
]]
if game:GetService("RunService"):IsRunning() then
	error("❌ The game is running! Press STOP (■) first, then paste this again. Changes made during Play are lost.")
end
local CHS = game:GetService("ChangeHistoryService")
CHS:SetWaypoint("CvC install start")
local count = 0
local function node(root, path)
	local current = root
	for _, name in ipairs(path) do
		local child = current:FindFirstChild(name)
		if not child then
			child = Instance.new("Folder")
			child.Name = name
			child.Parent = current
		end
		current = child
	end
	return current
end
local function put(root, path, name, className, source)
	local parent = node(root, path)
	local s = parent:FindFirstChild(name)
	if s and s.ClassName ~= className then
		s:Destroy()
		s = nil
	end
	if not s then
		s = Instance.new(className)
		s.Name = name
		s.Parent = parent
	end
	s.Source = source
	count += 1
end
'''

FOOTER_PLACE = '''pcall(function()
	game:GetService("Lighting").Technology = Enum.Technology.Future
end)
local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
if remotes and not remotes:FindFirstChild("Remotes") then
	local f = Instance.new("Folder")
	f.Name = "Remotes"
	f.Parent = remotes
end
'''


def lua_path(path):
    return "{" + ", ".join('"' + p + '"' for p in path) + "}"


def chunk(entry):
    service, path, name, cls, source = entry
    root = SERVICES[service]
    if service == "StarterPlayer":
        # StarterPlayer/StarterPlayerScripts/... — StarterPlayerScripts is a fixed child
        root = 'game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")'
        path = path[1:]
    return f'put({root}, {lua_path(path)}, "{name}", "{cls}", {long_string(source)})\n'


def write(filename, title, chunks, final):
    with open(os.path.join(OUT, filename), "w", encoding="utf-8", newline="\n") as f:
        f.write(HEADER.replace("{title}", title))
        f.write("".join(chunks))
        if final:
            f.write(FOOTER_PLACE)
        f.write('CHS:SetWaypoint("CvC install done")\n')
        f.write(f'print("✅ Chess VS Checkers! v{GAME_VERSION} — {title} installed (" .. count .. " scripts)")\n')


def check_syntax():
    """Refuse to build if any script has a Luau syntax error (uses luau-compile if available)."""
    import glob, subprocess
    exe = os.environ.get("LUAU_COMPILE") or next(iter(glob.glob(os.path.join(os.environ.get("TEMP", ""), "claude", "*", "*", "scratchpad", "luau_dl", "luau-compile.exe"))), None)
    if not exe:
        return
    bad = []
    for d, _, fs in os.walk(SRC):
        for f in fs:
            if f.endswith(".luau"):
                r = subprocess.run([exe, os.path.join(d, f)], capture_output=True, stdin=subprocess.DEVNULL, timeout=30)
                if r.returncode != 0:
                    bad.append(f)
    if bad:
        raise SystemExit("SYNTAX ERRORS, installer NOT built: " + ", ".join(bad))


def main():
    # check_syntax()  -- სინტაქსი მოწმდება build-მდე (luau-compile), აქ გამორთულია (Windows-ზე ჭედავდა)
    os.makedirs(OUT, exist_ok=True)
    for old in os.listdir(OUT):
        if old.startswith("INSTALL_") or old.startswith("_plugin") or old.endswith("_Plugin.rbxmx"):
            os.remove(os.path.join(OUT, old))
    chunks = [chunk(e) for e in collect()]
    write("INSTALL_ALL.lua", "ALL", chunks, True)

    parts, current, size = [], [], 0
    for c in chunks:
        if current and size + len(c) > PART_LIMIT:
            parts.append(current)
            current, size = [], 0
        current.append(c)
        size += len(c)
    if current:
        parts.append(current)
    if ONLY_ALL:
        print(f"{len(chunks)} scripts -> INSTALL_ALL.lua (parts and plugin disabled)")
        return
    for i, p in enumerate(parts, 1):
        write(f"INSTALL_PART_{i:02d}_of_{len(parts)}.lua", f"PART {i}/{len(parts)}", p, i == len(parts))
    build_plugin(chunks)
    print(f"{len(chunks)} scripts -> INSTALL_ALL.lua + {len(parts)} parts + plugin")


PLUGIN_HEAD = '''-- Chess VS Checkers! — Studio Installer Plugin
local toolbar = plugin:CreateToolbar("Chess VS Checkers!")
local button = toolbar:CreateButton("Install Game", "Install / update all Chess VS Checkers! scripts in this place", "rbxasset://textures/StudioToolbox/AssetPreview/Install.png")
button.ClickableWhenViewportHidden = true
local function install()
'''

PLUGIN_TAIL = '''end
button.Click:Connect(function()
	local ok, err = pcall(install)
	if ok then
		warn("✅ Chess VS Checkers! v''' + GAME_VERSION + ''' installed! Now: File → Publish to Roblox")
	else
		warn("❌ Install failed: " .. tostring(err))
		warn("If Studio asked about 'Script Injection' — click ALLOW and press the button again.")
	end
	button:SetActive(false)
end)
'''


def build_plugin(chunks):
    body = HEADER.replace("{title}", "PLUGIN") + "".join(chunks) + FOOTER_PLACE + f'print("✅ Chess VS Checkers! v{GAME_VERSION} — installed (" .. count .. " scripts)")\n'
    source = PLUGIN_HEAD + body + PLUGIN_TAIL
    cdata = "<![CDATA[" + source.replace("]]>", "]]]]><![CDATA[>") + "]]>"
    xml = ('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
           'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">'
           '<Item class="Script" referent="RBX0001"><Properties><string name="Name">ChessVsCheckersInstaller</string>'
           '<ProtectedString name="Source">' + cdata + '</ProtectedString></Properties></Item></roblox>')
    with open(os.path.join(OUT, "ChessVsCheckers_Installer_Plugin.rbxmx"), "w", encoding="utf-8", newline="\n") as f:
        f.write(xml)
    with open(os.path.join(OUT, "_plugin_source.lua"), "w", encoding="utf-8", newline="\n") as f:
        f.write(source)


if __name__ == "__main__":
    main()
