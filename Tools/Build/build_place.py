#!/usr/bin/env python3
"""
Chess VS Checkers! - builds Roblox files from src/:

  Build/ChessVsCheckers.rbxlx        full place (open in Roblox Studio, then Publish)
  Build/Models/Shared.rbxmx          -> insert into ReplicatedStorage
  Build/Models/Server.rbxmx          -> insert into ServerScriptService
  Build/Models/Client.rbxmx          -> insert into StarterPlayer > StarterPlayerScripts

File naming (Rojo style):
  *.server.luau -> Script, *.client.luau -> LocalScript, *.luau -> ModuleScript, folders -> Folder
Modules planned for later stages that do not exist yet are added as empty placeholders.
"""
import os
from xml.sax.saxutils import escape

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SRC = os.path.join(ROOT, "src")
OUT = os.path.join(ROOT, "Build")

PLACEHOLDERS = {
    "ReplicatedStorage/Shared/Config": [("EconomyConfig", 4), ("ShopCatalog", 4), ("CodesConfig", 4), ("QuestConfig", 4)],
    "ReplicatedStorage/Shared/Visual": [("BoardThemes", 3)],
    "ServerScriptService/Server/Services": [
        ("DataService", 4), ("EconomyService", 4), ("ShopService", 4), ("GamePassService", 4), ("QuestService", 4),
        ("DailyRewardService", 4), ("CodesService", 4), ("FactionService", 4), ("LeaderboardService", 4),
        ("BalanceStatsService", 3),
    ],
    "StarterPlayer/StarterPlayerScripts/Client/Controllers": [
        ("BoardRenderer", 3), ("InputController", 3), ("EffectsController", 3), ("SoundController", 3),
    ],
    "StarterPlayer/StarterPlayerScripts/Client/UI": [
        ("HUD", 4), ("ShopUI", 4), ("InventoryUI", 4), ("QuestsUI", 4), ("DailyRewardUI", 4), ("CodesUI", 4),
        ("SettingsUI", 4), ("ResultsUI", 3),
    ],
}

_ref = [0]


def ref():
    _ref[0] += 1
    return "RBX%08X" % _ref[0]


def cdata(text):
    return "<![CDATA[" + text.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def item(cls, name, children="", source=None):
    props = f'<string name="Name">{escape(name)}</string>'
    if source is not None:
        props += f'<ProtectedString name="Source">{cdata(source)}</ProtectedString>'
    return f'<Item class="{cls}" referent="{ref()}"><Properties>{props}</Properties>{children}</Item>'


def placeholder_source(name, stage):
    return (f"--[[\n\t{name} — Chess VS Checkers!\n\tშეივსება ეტაპი {stage}-ში.\n]]\n\n"
            f"local {name} = {{}}\n\nreturn {name}\n")


def build_dir(path, rel):
    """Returns XML for the children of directory `path`."""
    parts = []
    entries = sorted(os.listdir(path))
    names = set()
    for e in entries:
        full = os.path.join(path, e)
        if os.path.isdir(full):
            names.add(e)
            parts.append(item("Folder", e, build_dir(full, rel + "/" + e)))
        elif e.endswith(".luau"):
            with open(full, encoding="utf-8") as f:
                src = f.read()
            if e.endswith(".server.luau"):
                n, cls = e[:-len(".server.luau")], "Script"
            elif e.endswith(".client.luau"):
                n, cls = e[:-len(".client.luau")], "LocalScript"
            else:
                n, cls = e[:-len(".luau")], "ModuleScript"
            names.add(n)
            parts.append(item(cls, n, source=src))
    for name, stage in PLACEHOLDERS.get(rel, []):
        if name not in names:
            parts.append(item("ModuleScript", name, source=placeholder_source(name, stage)))
    if rel == "ReplicatedStorage/Shared" and "Remotes" not in names:
        parts.append(item("Folder", "Remotes"))
    return "".join(parts)


HEADER = ('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" '
          'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
          'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">')


def main():
    os.makedirs(os.path.join(OUT, "Models"), exist_ok=True)

    shared = item("Folder", "Shared", build_dir(os.path.join(SRC, "ReplicatedStorage", "Shared"), "ReplicatedStorage/Shared"))
    server = item("Folder", "Server", build_dir(os.path.join(SRC, "ServerScriptService", "Server"), "ServerScriptService/Server"))
    client = item("Folder", "Client", build_dir(os.path.join(SRC, "StarterPlayer", "StarterPlayerScripts", "Client"),
                                                "StarterPlayer/StarterPlayerScripts/Client"))

    for name, xml in (("Shared", shared), ("Server", server), ("Client", client)):
        with open(os.path.join(OUT, "Models", name + ".rbxmx"), "w", encoding="utf-8") as f:
            f.write(HEADER + xml + "</roblox>")

    place = (HEADER
             + item("ReplicatedStorage", "ReplicatedStorage", shared)
             + item("ServerScriptService", "ServerScriptService", server)
             + item("StarterPlayer", "StarterPlayer",
                    item("StarterPlayerScripts", "StarterPlayerScripts", client)
                    + item("StarterCharacterScripts", "StarterCharacterScripts"))
             + "</roblox>")
    with open(os.path.join(OUT, "ChessVsCheckers.rbxlx"), "w", encoding="utf-8") as f:
        f.write(place)

    count = place.count('class="ModuleScript"') + place.count('class="Script"') + place.count('class="LocalScript"')
    print(f"Built place with {count} scripts -> {os.path.join(OUT, 'ChessVsCheckers.rbxlx')}")


if __name__ == "__main__":
    main()
