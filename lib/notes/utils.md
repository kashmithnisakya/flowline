# utils

## fmtEstimate

A task estimate for display: whole numbers drop the ".0", so "3" not "3.0"
and "1.5" stays. Shared by the card and the table so they read alike.

## parseEstimate

A form estimate string to the float the walker stores. Empty or unparseable
reads as 0.0 (unestimated); a number input already keeps out non-numerics.

## normalizeRepoInput

Accepts a pasted GitHub URL (https/ssh, optional .git) or bare org/repo
and returns the normalized org/repo form ("" when nothing usable).
