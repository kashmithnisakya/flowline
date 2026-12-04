impl page -> JsxPage {
    has loggedIn: bool = False;
    async can with entry {
        stored = jacIsLoggedIn();
        loggedIn = stored;
        if stored {
            loggedIn = await checkSession();
        }
    }

    return <div className="min-h-svh overflow-x-clip bg-background text-foreground">
        <SiteNav loggedIn={loggedIn} />
        <main>
            <Hero loggedIn={loggedIn} />
            <ProductShot />
            <div className="lp-wrap"><StepDraw /><StepMove /></div>
            <StepHandOff />
            <div className="lp-wrap">
                <StepConnect />
                <StepSee />
                <Faq />
                <ClosingCta loggedIn={loggedIn} />
            </div>
        </main>
        <SiteFooter />
    </div>;
}
