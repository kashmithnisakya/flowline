impl OrganizationSection -> JsxElement {
    has draft: str = cachedOrgName(),
        saved: str = cachedOrgName(),
        loading: bool = not bool(cachedOrgName()),
        saving: bool = False;

    async can with entry {
        await load();
    }

    async def load {
        try {
            profile = await fetchProfile();
            name = str(profile["org_name"]) if profile["org_name"] else "";
            untouched = draft == saved;
            saved = name;
            if untouched {
                draft = name;
            }
        } except Exception as e {
            toast.error("Could not load your organization details");
        }
        loading = False;
    }
    async def save {
        org = draft.strip();
        if not org or org == saved or saving {
            return;
        }
        saving = True;
        try {
            ok = await patchProfile({"org_name": org});
            if ok {
                saved = org;
                w: any = window;
                w.dispatchEvent(
                    new(w.CustomEvent, "flowline:org-renamed", {"detail": {"name": org}})
                );
                toast.success("Organization renamed");
            } else {
                toast.error("Could not save that name");
            }
        } except Exception as e {
            toast.error("Could not save that name");
        }
        saving = False;
    }

    changed = bool(draft.strip()) and draft.strip() != saved;
    return <SectionPanel section="organization" title="Organization">
        <div>
            <SettingRow
                label="Name"
                hint="Shown in the top bar and the account menu."
                htmlFor="org-name"
            >
                {
                    if loading {
                        <Skeleton key="sk" className="h-8 w-full sm:w-[280px]" />
                    } else {
                        <form
                            key="form"
                            className="flex flex-wrap items-center gap-2"
                            onSubmit={lambda (e: any) {
                                e.preventDefault();
                                launch(save());
                            }}
                        >
                            <Input
                                id="org-name"
                                className="h-8 w-full min-w-0 sm:w-[280px]"
                                value={draft}
                                placeholder="Acme Robotics"
                                onChange={lambda (e: any) { draft = e.target.value; }}
                            />
                            {
                                if changed {
                                    <Button key="save" type="submit" size="sm" disabled={saving}>
                                        {
                                            if saving {
                                                <Spinner key="sp" />
                                            }
                                        }
                                        {"Saving…" if saving else "Save"}
                                    </Button>
                                }
                            }
                            {
                                if changed {
                                    <Button
                                        key="cancel"
                                        type="button"
                                        variant="ghost"
                                        size="sm"
                                        disabled={saving}
                                        onClick={lambda { draft = saved; }}
                                    >
                                    Cancel
                                </Button>
                                }
                            }
                        </form>
                    }
                }
            </SettingRow>
            <SettingRow label="AI" hint="Responsibilities, runs and what is sent">
                <Button asChild={True} variant="outline" size="sm">
                    <Link to="/ai"><AiMark />
                            Open AI
                        </Link>
                </Button>
            </SettingRow>
        </div>
    </SectionPanel>;
}
