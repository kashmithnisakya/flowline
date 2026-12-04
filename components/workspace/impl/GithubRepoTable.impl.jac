impl GithubRepoTable(
    repos: list[RepoView],
    onOpen: Callable[[str], any],
    onAdd: Callable[[], any],
    onSync: Callable[[str, bool], any],
    onDone: Callable[[str, bool], any],
    onClose: Callable[[str, bool], any],
    onLabels: Callable[[str, bool], any],
) -> JsxElement {
    return <div>
        <div className="overflow-x-auto">
            <div className="min-w-[680px]">
                <div className={REPO_COLS + " min-h-8 border-b text-xs text-text-tertiary"}>
                    <span>Repository</span>
                    <span>Project</span>
                    {
                        for col in HEADS {
                            <span key={col[0]} className="text-center" title={col[1]}>
                                {col[0]}
                            </span>
                        }
                    }
                </div>
                {
                    for r in repos {
                        <GithubRepoRow
                            key={r.id}
                            repo={r}
                            onOpen={onOpen}
                            onSync={onSync}
                            onDone={onDone}
                            onClose={onClose}
                            onLabels={onLabels}
                        />
                    }
                }
            </div>
        </div>
        <div className="flex flex-wrap items-center gap-x-3 gap-y-2 px-4 py-2.5">
            <Button size="sm" variant="outline" onClick={lambda { onAdd() }}><IconPlus />
                    Add repository
                </Button>
            <p className="meta min-w-0 flex-1 basis-[240px]">
                    Done closes and Sync labels write to GitHub. Open a repository for what each switch does.
                </p>
            <button
                type="button"
                className="text-[13px] text-text-secondary underline underline-offset-[3px] hover:text-text-primary"
                onClick={lambda { onOpen(repos[0].id) }}
            >
                    Import issues
                </button>
        </div>
    </div>;
}
