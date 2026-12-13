"""Exercise edition routing and generated NPCs with FG's Lua runtime."""
from pathlib import Path
from lua_runtime import run

root = Path(__file__).resolve().parents[1]
source = b""
for name, filename in (
    ("QuickSummonTokens", "tokens.lua"),
    ("QuickSummonRules", "rules.lua"),
    ("QuickSummonModern", "modern.lua"),
    ("QuickSummonFeatures", "features.lua"),
    ("QuickSummonLegacy", "legacy.lua"),
    ("QuickSummon", "manager.lua"),
):
    script = (root / "scripts" / filename).read_bytes()
    source += (
        f"{name}={{}}\nsetfenv(assert(loadstring([====[".encode()
        + script
        + f"]====])),setmetatable({name},{{__index=_G}}))()\n".encode()
    )
run(source + (root / "tests/modern.lua").read_bytes(), "modern")
print("PASS: mixed campaigns, modern forms and damage, templates, class choices, resource and slot handling")
