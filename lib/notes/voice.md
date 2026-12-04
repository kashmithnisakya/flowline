# voice

Dictation via the browser's Web Speech API (byLLM has no audio surface, and
this route needs no key or server trip). A progressive enhancement: hasVoice()
gates the mic button, so Firefox/Safari see a plain composer. Chromium-only in
practice, and Chrome ships the audio to a Google service.

## _voice

Module-level mutable holder rather than a rebindable `glob`: only one
recogniser may run at a time, and starting a second throws InvalidStateError.

## _ctor

SpeechRecognition is not in the DOM typings the checker carries, so reach it
through an untyped alias.

## hasVoice

True when this browser can transcribe. Everything else is gated on it.

## startVoice

Begin dictating. `onText` fires on every interim result so the composer fills
in as the user speaks; `onEnd` fires once, on silence or on error, and is the
only place the caller should clear its "listening" flag.

SpeechRecognitionResultList is array-like but not reliably iterable,
so walk it by index.

## stopVoice

Stop dictating. Safe to call when nothing is running.

Clear first: stop() throws if the recogniser already ended on its own,
and the handle is dead either way.
