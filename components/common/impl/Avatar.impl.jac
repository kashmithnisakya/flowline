impl hashOf(name: str, buckets: int) -> int {
    total = 0;
    for ch in name {
        total = total + ord(ch);
    }
    return total % buckets;
}

impl hueFor(name: str, color: str = "") -> str {
    if color {
        return KEY_HUE[color] if color in KEY_HUE else KEY_HUE["slate"];
    }
    return HUES[hashOf(name, 8)];
}

impl dotFor(name: str) -> str {
    return DOTS[hashOf(name, 5)];
}

impl initials(name: str) -> str {
    parts = [p for p in name.split() if p];
    if len(parts) == 0 {
        return "?";
    }
    last = parts[1][:1] if len(parts) > 1 else "";
    return (parts[0][:1] + last).upper();
}

impl Avatar(name: str, size: str = "sm", className: str = "", color: str = "") -> JsxElement {
    return <span
        className={"inline-flex shrink-0 select-none items-center justify-center rounded-full font-semibold leading-none tracking-normal " + SIZES.get(size, SIZES["sm"]) + " " + hueFor(name, color) + ((" " + className) if className else "")}
        title={name}
        aria-label={name}
        role="img"
    >{initials(name)}</span>;
}

impl AvatarStack(names: list[str], max: int = 3, size: str = "xs") -> JsxElement {
    shown = names[:max];
    extra = len(names) - len(shown);
    return <span className="inline-flex shrink-0 items-center -space-x-px" title={", ".join(names)}>
        {
            for (i, n) in enumerate(shown) {
                <Avatar key={str(i)} name={n} size={size} className="ring-2 ring-card" />
            }
        }
        {
            if extra > 0 {
                <span
                    key="more"
                    className={"inline-flex shrink-0 items-center justify-center rounded-full bg-muted font-medium text-muted-foreground ring-2 ring-card " + SIZES.get(size, SIZES["xs"])}
                >{"+" + str(extra)}</span>
            }
        }
    </span>;
}
