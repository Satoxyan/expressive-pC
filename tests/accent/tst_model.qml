import QtQuick
import QtTest
import "../../services/AccentPickerModel.js" as Model

TestCase {
    name: "AccentPickerModel"

    function test_upperAndDedup() {
        compare(Model.charsFor(["s", "σ", "ς"], true), ["S", "Σ"])
        compare(Model.charsFor(["à", "á"], false), ["à", "á"])
    }

    function test_firstArrowPicksMiddle() {
        compare(Model.firstIndex(65, -1), 31)
        compare(Model.firstIndex(65, 1), 32)
        compare(Model.firstIndex(4, 1), 2)
        compare(Model.firstIndex(1, -1), 0)
        compare(Model.firstIndex(0, 1), -1)
    }

    function test_moveClampsAndStartsFromMiddle() {
        compare(Model.move(-1, -1, 65), 31)
        compare(Model.move(-1, 1, 65), 32)
        compare(Model.move(0, -1, 65), 0)
        compare(Model.move(64, 1, 65), 64)
        compare(Model.move(31, 1, 65), 32)
        compare(Model.move(-1, 1, 0), -1)
    }

    function test_displayCombiningMark() {
        compare(Model.display("\u0304"), "\u25cc\u0304")
        compare(Model.display("\u05b0"), "\u25cc\u05b0")
        compare(Model.display("ɑ\u0304"), "ɑ\u0304")
        compare(Model.display("₀"), "₀")
    }

    function test_result() {
        compare(Model.textFor(["à", "á"], 1, "a", false), "á")
        compare(Model.textFor(["à", "á"], -1, "a", false), "a")
        compare(Model.textFor(["à", "á"], -1, "a", true), "A")
        compare(Model.textFor([], -1, "4", true), "4")
    }
}
