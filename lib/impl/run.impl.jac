impl kept(made: any) -> Kept {
    got = await made;
    return Kept(value=got);
}

impl promised(made: any) -> any {
    return Promise.resolve(None).then(lambda -> any { return made; });
}

impl shared(made: any) -> any {
    return promised(kept(made));
}

impl launch(made: any) {
    promised(made);
}

impl together(made: list[any]) -> any {
    return Promise.all([shared(one) for one in made]);
}
