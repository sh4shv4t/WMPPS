import unittest
import sys
import os
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))
from app.controllers.auth_controller import AuthController

class TestAuthController(unittest.TestCase):

    def setUp(self):
        self.auth_controller = AuthController()

    def test_login_success(self):
        result = self.auth_controller.login('test_user', 'correct_password')
        self.assertTrue(result['success'])
        self.assertIn('token', result)

    def test_login_failure(self):
        result = self.auth_controller.login('test_user', 'wrong_password')
        self.assertFalse(result['success'])
        self.assertNotIn('token', result)

    def test_register_user(self):
        result = self.auth_controller.register('new_user', 'new_password')
        self.assertTrue(result['success'])
        self.assertEqual(result['message'], 'User registered successfully')

    def test_register_existing_user(self):
        self.auth_controller.register('existing_user', 'password')
        result = self.auth_controller.register('existing_user', 'password')
        self.assertFalse(result['success'])
        self.assertEqual(result['message'], 'User already exists')

if __name__ == '__main__':
    unittest.main()