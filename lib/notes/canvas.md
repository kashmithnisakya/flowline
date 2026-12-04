# canvas

Canvas helpers: what a node shows, how a connection is drawn and what a flow
needs before an agent can run it. Pure data, nothing from the browser.

## nodeText

The one line a node carries.

## edgePath

A smooth line from one node's right edge to another's left.

## flowProblems

What stops this flow from running, in words. Empty means it is ready.

## drawnOf

The server keeps a canvas as typed nodes and edges (`kind`, `src`, `dst`);
the designer draws with dicts keyed `type`, `from` and `to`. These two
convert at the page's edge, so nothing else in the designer changes.

