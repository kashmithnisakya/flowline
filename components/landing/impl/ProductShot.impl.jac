impl ProductShot -> JsxElement {
    return <div className="lp-wrap pb-2">
        <div
            role="img"
            aria-label="The Flowline board with sample tasks: a line of five steps with tasks stacked under each, and an AI code review running on the Review step."
            className="lp-shot"
        >
            <div className="lp-shot-in flex">
                <ShotSidebar />
                <div className="min-w-0 flex-1">
                    <ShotHead />
                    <ShotBar />
                    {
                        for s in SHOT_STEPS {
                            <ShotGroup key={s.name} step={s} />
                        }
                    }
                </div>
            </div>
        </div>
    </div>;
}
