glob:pub SECTIONS: list[list[str]] = [
    ["organization", "Organization"],
    ["people", "People"],
    ["projects", "Projects"],
    ["roles", "Roles"],
    ["github", "GitHub"],
    ["preferences", "Preferences"],
];
def:pub askedSection(path: str, search: str) -> str;
def:pub currentFromAddress -> str;
