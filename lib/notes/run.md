# run

Running a coroutine nothing awaits. Calling an `async def` only makes a
coroutine, and a browser space has no tasks to give one to. JavaScript runs
the coroutine a Jac function gives it, as a promise, so these hand the
coroutine over as a function's result.

## Kept

A result that went through a promise. A dict a promise settles to comes back
a JavaScript object; held in an object of Jac's it comes back as it was.

## Kept.value

The result.

## kept

Await `made` and hold what it gives in a `Kept`.

## promised

A promise of what `made` settles to: a coroutine's result once it has run,
any other value itself. The result is JavaScript's from then on, so use it
for work whose result nothing reads.

## shared

A promise of the `Kept` holding the coroutine's result, for one load that
several callers wait for: each awaits the promise and reads `.value`. A
coroutine itself can be awaited once only.

## launch

Run `made` without waiting for it: `launch(save())`. A handler prop may be a
plain function or an `async def`, so a component calls one as
`launch(onSave())`: a plain one has already run, and an async one's coroutine
runs after the current handler. What it raises is the browser's unhandled
rejection.

## together

Run the coroutines of `made` at once and give a promise of their results, in
order, each in a `Kept`: `got = await together([loadTasks(), loadPeople()])`,
then `got[0].value`.
