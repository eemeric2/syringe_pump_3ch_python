import unittest
from unittest.mock import Mock, call

import serial

from syringe_pump_3ch_python import PumpMonitorGUI


class ManualRewardTests(unittest.TestCase):
    def setUp(self):
        self.app = PumpMonitorGUI.__new__(PumpMonitorGUI)
        self.app.log_text = Mock()

    def test_sends_command_and_logs_for_each_pump(self):
        self.app.serial_connection = Mock(is_open=True)

        for pump_num in (1, 2, 3):
            with self.subTest(pump_num=pump_num):
                self.app.manual_reward(pump_num)
                self.app.serial_connection.write.assert_called_with(
                    f"!ManualReward {pump_num}\r\n".encode()
                )
                index, entry, tag = self.app.log_text.insert.call_args.args
                self.assertEqual(index, "end")
                self.assertIn(f"Manual reward command sent for Pump {pump_num}", entry)
                self.assertEqual(tag, "system")

        self.assertEqual(self.app.serial_connection.write.call_count, 3)
        self.assertEqual(
            self.app.log_text.config.call_args_list,
            [call(state="normal"), call(state="disabled")] * 3,
        )

    def test_disconnected_connection_logs_error_without_sending(self):
        for connection in (None, Mock(is_open=False)):
            with self.subTest(connection=connection):
                self.app.serial_connection = connection
                self.app.manual_reward(1)
                index, entry, tag = self.app.log_text.insert.call_args.args
                self.assertEqual(index, "end")
                self.assertIn("Not connected to Arduino", entry)
                self.assertEqual(tag, "error")
                if connection is not None:
                    connection.write.assert_not_called()

    def test_write_failure_logs_error(self):
        self.app.serial_connection = Mock(is_open=True)
        self.app.serial_connection.write.side_effect = serial.SerialException("port failed")

        self.app.manual_reward(1)

        index, entry, tag = self.app.log_text.insert.call_args.args
        self.assertEqual(index, "end")
        self.assertIn("Error sending manual reward: port failed", entry)
        self.assertEqual(tag, "error")
        self.app.log_text.insert.assert_called_once()


if __name__ == "__main__":
    unittest.main()
