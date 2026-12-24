import unittest
from notes import add_note


class NoteTests(unittest.TestCase):
    def test_valid_title(self):
        notes = []
        add_note(notes, "First")
        self.assertEqual(notes, ["First"])

    def test_surrounding_spaces_preserved(self):
        notes = []
        add_note(notes, "  Title  ")
        self.assertEqual(notes, ["  Title  "])

    def test_existing_notes_preserved(self):
        notes = ["One", "Two"]
        add_note(notes, "Three")
        self.assertEqual(notes, ["One", "Two", "Three"])

    def test_duplicate_title_allowed(self):
        notes = ["Same"]
        add_note(notes, "Same")
        self.assertEqual(notes, ["Same", "Same"])

    def test_empty_rejected_without_mutation(self):
        notes = ["Existing"]
        with self.assertRaises(ValueError):
            add_note(notes, "")
        self.assertEqual(notes, ["Existing"])

    def test_whitespace_rejected_without_mutation(self):
        notes = ["Existing"]
        with self.assertRaises(ValueError):
            add_note(notes, " \t\n ")
        self.assertEqual(notes, ["Existing"])

    def test_unicode_whitespace_rejected_without_mutation(self):
        notes = []
        with self.assertRaises(ValueError):
            add_note(notes, "\u00a0\u2003")
        self.assertEqual(notes, [])
