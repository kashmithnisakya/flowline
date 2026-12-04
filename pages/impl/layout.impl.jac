impl layout -> JsxLayout {
    has loggedIn: bool = jacIsLoggedIn(),
        orgName: str = cachedOrgName(),
        account: str = cachedAccount(),
        themeChoice: str = "system",
        paletteOpen: bool = False,
        askOpen: bool = False,
        wide: bool = False,
        narrow: bool = False,
        prevPath: Ref[any] = Ref(),
        popped: Ref[any] = Ref();

    async can with entry {
        applyTheme(getThemePref());
        watchTheme();
        themeChoice = getThemePref();
        if loggedIn {
            await loadMe();
        }
    }

    async def loadMe {
        try {
            data: any = await fetchMe();
            if not jacIsLoggedIn() {
                if window.location.pathname not in PUBLIC_PATHS {
                    navigate("/login");
                }
                return;
            }
            profile: any = data["profile"] if data["profile"] else {};
            name = str(profile["org_name"]) if profile["org_name"] else "";
            if name {
                orgName = name;
                rememberOrgName(name);
            }
            idents: list[any] = data["identities"] if data["identities"] else [];
            who = "";
            for ident in idents {
                if not who and ident["type"] == "email" and ident["value"] {
                    who = str(ident["value"]);
                }
            }
            for ident in idents {
                if not who and ident["value"] {
                    who = str(ident["value"]);
                }
            }
            for ident in idents {
                if not who and ident["provider"] {
                    provider = str(ident["provider"]);
                    who = "Signed in with " + provider[:1].upper() + provider[1:];
                }
            }
            account = who;
            rememberAccount(who);
        } except Exception as e {
            return;
        }
    }
    async def logout {
        forgetSession();
        await jacLogout();
        window.location.href = "/login";
    }
    def pickTheme(pref: str) {
        setThemePref(pref);
        themeChoice = pref;
    }

    loc = useLocation();
    path = str(loc.pathname);
    useEffect(
        lambda -> any {
            w: any = window;
            onPop = lambda (e: any) { popped.current = True; };
            w.addEventListener("popstate", onPop, True);
            return lambda { w.removeEventListener("popstate", onPop, True); };
        },
        [],
    );
    useLayoutEffect(
        lambda {
            wasPop = popped.current;
            popped.current = False;
            if prevPath.current and prevPath.current != path and not wasPop and not loc.hash {
                w: any = window;
                w.scrollTo({"top": 0, "left": 0, "behavior": "instant"});
            }
        },
        [path, str(loc.search)],
    );
    useEffect(
        lambda {
            if prevPath.current == "/setup" and path != "/setup" {
                launch(loadMe());
            }
            prevPath.current = path;
        },
        [path],
    );

    chrome = loggedIn and path not in PUBLIC_PATHS;
    app = chrome and path != "/setup";
    title = "Setup" if path == "/setup" else "";
    for p in NAV_PAGES {
        if isCurrent(path, p["to"]) {
            title = p["label"];
        }
    }
    mod = modKey();
    openPalette = lambda { paletteOpen = True; };
    toggleAsk = lambda { askOpen = not askOpen; };

    if path not in PUBLIC_PATHS and not jacIsLoggedIn() {
        return <Navigate to="/login" replace={True} />;
    }
    if not chrome {
        return <div className="min-h-screen bg-background text-foreground">
            <Outlet />
            <Toasts narrow={narrow} askSheet={False} docked={False} tabBar={False} />
        </div>;
    }
    if not app {
        return <div className="min-h-screen bg-background text-foreground">
            <SetupBar orgName={orgName} onSignOut={logout} />
            <main className="px-4 pt-6 pb-6 sm:px-6 lg:px-10 lg:pt-8"><Outlet /></main>
            <Toasts narrow={narrow} askSheet={False} docked={False} tabBar={False} />
        </div>;
    }
    return <div className="flex min-h-screen items-start bg-background text-foreground">
        <Sidebar
            path={path}
            orgName={orgName}
            account={account}
            themeChoice={themeChoice}
            askOpen={askOpen}
            mod={mod}
            onSearch={openPalette}
            onAsk={toggleAsk}
            onTheme={pickTheme}
            onSignOut={logout}
        />
        <div className="min-w-0 flex-1">
            <PhoneHeader
                title={title}
                orgName={orgName}
                account={account}
                themeChoice={themeChoice}
                onSearch={openPalette}
                onTheme={pickTheme}
                onSignOut={logout}
            />
            <main
                className="px-4 pt-5 pb-[calc(5rem+env(safe-area-inset-bottom))] sm:px-6 lg:px-6 lg:pt-3.5 lg:pb-10"
            >
                <div
                    key={path}
                    className="animate-in fade-in duration-150 motion-reduce:animate-none"
                ><Outlet /></div>
            </main>
        </div>
        <AssistantDock
            open={askOpen}
            onOpenChange={lambda (o: bool) { askOpen = o; }}
            docked={wide}
            narrow={narrow}
        />
        <TabBar path={path} askOpen={askOpen} onAsk={toggleAsk} />
        <CommandPalette open={paletteOpen} onOpenChange={lambda (o: bool) { paletteOpen = o; }} />
        <Shortcuts onPalette={openPalette} onAsk={toggleAsk} />
        <ChromeEvents
            onRenamed={lambda (name: str) {
                orgName = name;
                rememberOrgName(name);
            }}
            onTheme={lambda { themeChoice = getThemePref(); }}
            onAsk={lambda { askOpen = True; }}
            onWide={lambda (v: bool) { wide = v; }}
            onNarrow={lambda (v: bool) { narrow = v; }}
        />
        <Toasts
            narrow={narrow}
            askSheet={askOpen and not wide}
            docked={askOpen and wide}
            tabBar={True}
        />
    </div>;
}
