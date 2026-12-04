impl _ctor -> any {
    w: any = window;
    return w.SpeechRecognition or w.webkitSpeechRecognition;
}

impl hasVoice -> bool {
    if _ctor() {
        return True;
    }
    return False;
}

impl startVoice(onText: Callable[[str], any], onEnd: Callable[[], any]) -> bool {
    Ctor = _ctor();
    if not Ctor {
        return False;
    }
    stopVoice();
    rec: any = new(Ctor);
    rec.lang = window.navigator.language or "en-US";
    rec.interimResults = True;
    rec.continuous = False;
    rec.maxAlternatives = 1;
    rec.onresult = lambda (e: any) {
        text = "";
        i = 0;
        while i < e.results.length {
            text = text + e.results[i][0].transcript;
            i = i + 1;
        }
        launch(onText(text));
    };
    rec.onerror = lambda (e: any) { onEnd() };
    rec.onend = lambda { onEnd() };
    try {
        rec.start();
    } except Exception as e {
        launch(onEnd());
        return False;
    }
    _voice["rec"] = rec;
    return True;
}

impl stopVoice {
    rec: any = _voice["rec"];
    if not rec {
        return;
    }
    _voice["rec"] = None;
    try {
        rec.stop();
    } except Exception as e {
        _voice["rec"] = None;
    }
}
