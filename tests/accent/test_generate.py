import importlib.util
import pathlib
import unittest

ROOT = pathlib.Path(__file__).parents[2]
SPEC = importlib.util.spec_from_file_location(
    "generate_powertoys_accents", ROOT / "scripts/accent/generate_powertoys_accents.py")
gen = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(gen)

FIXTURE = '''
public static readonly IReadOnlyList<LanguageInfo> All = Array.AsReadOnly<LanguageInfo>(
[
    new(Language.ZZ, "Zed", LanguageGroup.Language, new Dictionary<LetterKey, string[]>
    {
        [LetterKey.VK_A] = ["ą", "á"],
        [LetterKey.VK_COMMA] = ["∙"],
    }),
    new(Language.SPECIAL, "Special", LanguageGroup.Special, new Dictionary<LetterKey, string[]>
    {
        [LetterKey.VK_A] = ["á", "∀"],
        [LetterKey.VK_1] = ["₁", "¹"],
    }),
]);

/// <summary>
public static readonly IReadOnlyList<LanguageGroup> GroupDisplayOrder = Array.AsReadOnly<LanguageGroup>(
[
    LanguageGroup.UserDefined,
    LanguageGroup.Language,
    LanguageGroup.Special,
]);

public static readonly IReadOnlyList<Language> DisplayOrder = Array.AsReadOnly<Language>(
[
    Language.ZZ,
    Language.SPECIAL,
]);
'''


class GenerateTest(unittest.TestCase):
    def test_ordersByGroupThenDisplayOrderAndDropsDuplicates(self):
        table = gen.build_table(FIXTURE)
        self.assertEqual(table["a"], ["ą", "á", "∀"])
        self.assertEqual(table["1"], ["₁", "¹"])

    def test_keepsOnlyLettersAndDigits(self):
        table = gen.build_table(FIXTURE)
        self.assertNotIn(",", table)

    def test_decodesUnicodeEscapes(self):
        table = gen.build_table(FIXTURE.replace('[LetterKey.VK_A] = ["ą", "á"]',
                                                 '[LetterKey.VK_A] = ["\\u0300", "a"]'))
        self.assertEqual(table["a"][0], "\u0300")

    def test_jsOutputIsAValidTable(self):
        js = gen.to_js(gen.build_table(FIXTURE))
        self.assertIn('var characters = {', js)
        self.assertIn('"a": ["ą", "á", "∀"]', js)


if __name__ == "__main__":
    unittest.main()
