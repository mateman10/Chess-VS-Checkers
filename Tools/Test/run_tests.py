#!/usr/bin/env python3
"""
Bundles the pure-logic Luau modules (Rules, Configs, BotService) with a fake
Roblox `script` / `game` / `require` and runs a Luau test file with luau.exe.

Usage: python run_tests.py <path-to-luau.exe> <test.luau> [args...]
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
SRC = os.path.join(ROOT, "src")

MODULES = [
    "ReplicatedStorage/Shared/Config/BalanceConfig",
    "ReplicatedStorage/Shared/Config/PieceConfig",
    "ReplicatedStorage/Shared/Config/AbilityConfig",
    "ReplicatedStorage/Shared/Config/TileConfig",
    "ReplicatedStorage/Shared/Config/BotConfig",
    "ReplicatedStorage/Shared/Rules/BoardState",
    "ReplicatedStorage/Shared/Rules/MoveGenerator",
    "ReplicatedStorage/Shared/Rules/RulesEngine",
    "ServerScriptService/Server/Services/BotService",
    "ReplicatedStorage/Shared/Config/EconomyConfig",
    "ReplicatedStorage/Shared/Config/ShopCatalog",
    "ReplicatedStorage/Shared/Config/QuestConfig",
    "ReplicatedStorage/Shared/Config/CodesConfig",
]

PRELUDE = r'''
local __loaders, __cache = {}, {}
local __nodeMeta
local function __node(path)
    return setmetatable({ __path = path }, __nodeMeta)
end
__nodeMeta = {
    __index = function(t, k)
        if k == "Parent" then
            local p = string.match(rawget(t, "__path"), "^(.*)/[^/]+$")
            return __node(p or "")
        elseif k == "WaitForChild" or k == "FindFirstChild" then
            return function(self, name) return __node(rawget(self, "__path") .. "/" .. name) end
        elseif k == "Name" then
            return string.match(rawget(t, "__path"), "([^/]+)$")
        end
        return __node(rawget(t, "__path") .. "/" .. k)
    end,
}
game = { GetService = function(_, name) return __node(name) end }
local __rawrequire = require
require = function(n)
    if type(n) == "table" and rawget(n, "__path") then
        local p = rawget(n, "__path")
        if __cache[p] == nil then
            local loader = __loaders[p]
            if not loader then error("module not found: " .. p) end
            __cache[p] = loader()
        end
        return __cache[p]
    end
    return __rawrequire(n)
end
'''


def bundle(test_path):
    parts = [PRELUDE]
    for m in MODULES:
        with open(os.path.join(SRC, *m.split("/")) + ".luau", encoding="utf-8") as f:
            code = f.read()
        parts.append(f'__loaders["{m}"] = function()\nlocal script = __node("{m}")\n{code}\nend\n')
    with open(test_path, encoding="utf-8") as f:
        parts.append(f.read())
    return "\n".join(parts)


def main():
    luau = sys.argv[1]
    test = sys.argv[2]
    out = os.path.join(os.environ.get("TEMP", HERE), "cvc_test_bundle.luau")
    with open(out, "w", encoding="utf-8") as f:
        f.write(bundle(test))
    r = subprocess.run([luau, out] + (["-a"] + sys.argv[3:] if len(sys.argv) > 3 else []))
    sys.exit(r.returncode)


if __name__ == "__main__":
    main()
