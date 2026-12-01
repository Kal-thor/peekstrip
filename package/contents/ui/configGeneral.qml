import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_stripWidth: widthSpin.value
    property alias cfg_showDivider: dividerBox.checked
    property alias cfg_peekOnHover: hoverBox.checked
    property alias cfg_peekDelay: delaySpin.value

    readonly property var presets: [
        { label: i18n("Hairline (4 px)"), px: 4 },
        { label: i18n("Windows (8 px, default)"), px: 8 },
        { label: i18n("Slim (12 px)"), px: 12 },
        { label: i18n("Wide (20 px)"), px: 20 },
        { label: i18n("Custom…"), px: -1 }
    ]

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: presetBox
            Kirigami.FormData.label: i18n("Width:")
            model: presets.map(p => p.label)
            currentIndex: {
                const i = presets.findIndex(p => p.px === widthSpin.value)
                return i >= 0 ? i : presets.length - 1
            }
            onActivated: index => {
                if (presets[index].px > 0) widthSpin.value = presets[index].px
            }
        }
        QQC2.SpinBox {
            id: widthSpin
            Kirigami.FormData.label: i18n("Custom width (px):")
            from: 2; to: 64
        }
        QQC2.CheckBox {
            id: dividerBox
            Kirigami.FormData.label: i18n("Look:")
            text: i18n("Divider line on the inner edge")
        }
        QQC2.CheckBox {
            id: hoverBox
            Kirigami.FormData.label: i18n("Hover:")
            text: i18n("Peek at the desktop while the pointer rests on the strip")
        }
        QQC2.SpinBox {
            id: delaySpin
            Kirigami.FormData.label: i18n("Peek delay (ms):")
            enabled: hoverBox.checked
            from: 0; to: 3000; stepSize: 100
        }
    }
}
