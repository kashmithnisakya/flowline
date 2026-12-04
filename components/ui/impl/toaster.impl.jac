impl Toaster(**props: any) -> JsxElement {
    theme = props.get("theme") or "system";
    return <SonnerPrimitive
        theme={theme}
        className="toaster group"
        toastOptions={{"classNames": {"toast": "rounded-2xl"}}}
        style={{"--normal-bg": "var(--popover)", "--normal-text": "var(--popover-foreground)", "--normal-border": "var(--border)", "--border-radius": "var(--radius)"}}
        {...props}
    />;
}
