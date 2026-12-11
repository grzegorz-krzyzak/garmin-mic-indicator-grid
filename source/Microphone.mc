// SPDX-License-Identifier: Apache-2.0
import Toybox.Audio;
import Toybox.Lang;

//! The microphone, recording only so that the watch shows its sign. Every piece of audio is dropped at once -
//! nothing is kept or sent.
class Microphone {

    var failed as Boolean = false;

    function initialize() {
    }

    function start() as Void {
        try {
            Audio.Capture.initializeAudioCapture(self, {
                :format => {
                    :containerFormat => Audio.CONTAINER_OGG,
                    :codec => Audio.CODEC_OPUS,
                    :frequency => Audio.FREQ_16_KHZ,
                    :channels => Audio.CHANNEL_MONO
                },
                :windowSize => 1024,
                :windowFilledBehavior => Audio.Capture.WINDOW_FILLED_CONTINUE
            });
            Audio.Capture.start();
        } catch (e) {
            failed = true;
        }
    }

    function stop() as Void {
        if (isOn()) {
            Audio.Capture.stop();
        }
    }

    function isOn() as Boolean {
        return !failed && Audio.Capture.getState() == Audio.Capture.CAPTURE_CAPTURING;
    }

    // --- Audio.Capture callbacks ---

    function onData(audioData as ByteArray) as Void {
        // dropped
    }

    function onError(captureError as Audio.Capture.Error) as Void {
        failed = true;
    }

    function onComplete() as Void {
    }
}
