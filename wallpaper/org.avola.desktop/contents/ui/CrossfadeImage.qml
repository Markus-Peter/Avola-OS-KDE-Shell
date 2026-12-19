// One picture that fades into the next one when `source` changes. Two images
// are stacked; the new one loads into the hidden slot and the two fade into
// each other, so a colour change or a switch between day and night is soft.
import QtQuick

Item {
    id: layer

    property url source
    property real strength: 1.0      // opacity of the visible picture, 0..1
    property int fadeDuration: 1500  // milliseconds

    property bool loadIntoA: true    // the slot that takes the next picture
    property bool visibleA: false    // which slot is showing

    onSourceChanged: {
        if (source.toString() !== "") {
            show(source);
        }
    }
    onStrengthChanged: applyStrength()

    function show(url) {
        if (loadIntoA) {
            imageA.source = url;
        } else {
            imageB.source = url;
        }
        visibleA = loadIntoA;
        loadIntoA = !loadIntoA;
        applyStrength();
    }

    function applyStrength() {
        imageA.opacity = visibleA ? strength : 0;
        imageB.opacity = visibleA ? 0 : strength;
    }

    Image {
        id: imageA
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        opacity: 0
        Behavior on opacity {
            NumberAnimation { duration: layer.fadeDuration; easing.type: Easing.InOutQuad }
        }
    }

    Image {
        id: imageB
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        opacity: 0
        Behavior on opacity {
            NumberAnimation { duration: layer.fadeDuration; easing.type: Easing.InOutQuad }
        }
    }
}
