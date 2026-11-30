from django.test import SimpleTestCase
from app import calc


class CalcTests(SimpleTestCase):
    def test_add_func(self):
        res =  calc.add(5, 4)

        self.assertEqual(res, 9)

    def test_subtract_func(self):
        res = calc.subtract(2, 5)
        self.assertEqual(res, -3)
