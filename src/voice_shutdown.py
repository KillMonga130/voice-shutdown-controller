import speech_recognition as sr
import os
import sys
import time
from datetime import datetime

class VoiceShutdownController:
    def __init__(self):
        self.recognizer = sr.Recognizer()
        self.microphone = sr.Microphone()
        
        # Calibrate microphone for ambient noise
        print("Calibrating microphone for ambient noise...")
        with self.microphone as source:
            self.recognizer.adjust_for_ambient_noise(source, duration=2)
        print("Calibration complete!")
        
        # Shutdown commands that will trigger the shutdown
        self.shutdown_commands = [
            "shutdown computer",
            "shut down computer", 
            "shutdown pc",
            "shut down pc",
            "turn off computer",
            "power off",
            "shutdown now",
            "shut down now"
        ]
        
        # Exit commands to stop the program
        self.exit_commands = [
            "exit program",
            "stop listening",
            "quit program",
            "goodbye"
        ]

    def listen_for_command(self):
        """Listen for voice commands"""
        try:
            with self.microphone as source:
                print("Listening for command... (say 'shutdown computer' or 'exit program')")
                # Listen with timeout
                audio = self.recognizer.listen(source, timeout=1, phrase_time_limit=5)
            
            # Recognize speech using Google's speech recognition
            command = self.recognizer.recognize_google(audio).lower()
            print(f"You said: '{command}'")
            return command
            
        except sr.WaitTimeoutError:
            # Timeout - no speech detected
            return None
        except sr.UnknownValueError:
            print("Could not understand audio")
            return None
        except sr.RequestError as e:
            print(f"Error with speech recognition service: {e}")
            return None

    def shutdown_computer(self, delay=10):
        """Shutdown the computer with a delay"""
        print(f"\n⚠️  SHUTDOWN INITIATED! ⚠️")
        print(f"Computer will shutdown in {delay} seconds...")
        print("Press Ctrl+C to cancel!")
        
        try:
            for i in range(delay, 0, -1):
                print(f"Shutting down in {i} seconds...", end='\r')
                time.sleep(1)
            
            print("\nShutting down now!")
            # Windows shutdown command
            os.system("shutdown /s /t 0")
            
        except KeyboardInterrupt:
            print("\n\nShutdown cancelled by user!")
            return False
        
        return True

    def process_command(self, command):
        """Process the recognized command"""
        if command is None:
            return True  # Continue listening
        
        # Check for shutdown commands
        for shutdown_cmd in self.shutdown_commands:
            if shutdown_cmd in command:
                print(f"✅ Shutdown command recognized: '{command}'")
                
                # Ask for confirmation
                print("Are you sure you want to shutdown? Say 'yes' to confirm or 'no' to cancel.")
                
                # Listen for confirmation
                confirmation_start = time.time()
                while time.time() - confirmation_start < 10:  # 10 second timeout
                    confirmation = self.listen_for_command()
                    if confirmation:
                        if "yes" in confirmation or "confirm" in confirmation:
                            return self.shutdown_computer()
                        elif "no" in confirmation or "cancel" in confirmation:
                            print("Shutdown cancelled.")
                            return True
                
                print("No confirmation received. Shutdown cancelled.")
                return True
        
        # Check for exit commands
        for exit_cmd in self.exit_commands:
            if exit_cmd in command:
                print(f"✅ Exit command recognized: '{command}'")
                return False
        
        # Command not recognized
        print(f"Command '{command}' not recognized. Try 'shutdown computer' or 'exit program'")
        return True

    def run(self):
        """Main loop to run the voice controller"""
        print("🎤 Voice Shutdown Controller Started!")
        print("=" * 50)
        print("Available commands:")
        print("• Shutdown commands:", ", ".join(self.shutdown_commands[:4]) + "...")
        print("• Exit commands:", ", ".join(self.exit_commands[:2]) + "...")
        print("=" * 50)
        
        try:
            while True:
                command = self.listen_for_command()
                if not self.process_command(command):
                    break
                    
        except KeyboardInterrupt:
            print("\n\nProgram interrupted by user.")
        except Exception as e:
            print(f"An error occurred: {e}")
        finally:
            print("Voice Shutdown Controller stopped.")

if __name__ == "__main__":
    # Check if running as administrator (recommended for system operations)
    try:
        import ctypes
        is_admin = ctypes.windll.shell32.IsUserAnAdmin()
        if not is_admin:
            print("⚠️  Warning: Not running as administrator. Shutdown may not work properly.")
            print("For best results, run this script as administrator.")
            print()
    except:
        pass
    
    controller = VoiceShutdownController()
    controller.run()