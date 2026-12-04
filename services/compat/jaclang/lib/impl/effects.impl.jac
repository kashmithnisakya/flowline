impl effects(reads: list[str], writes: list[str]) -> Callable {
    return declare(reads=reads, writes=writes);
}
