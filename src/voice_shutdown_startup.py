import speech_recognition as sr
import os
import sys
import time
import logging
from datetime import datetime
import ctypes
from ctypes import wintypes
import threading

# Set up logging
log_dir = os.path.join(os.environ.get('PROGRAMDATA', 'C:\\ProgramData'), 'VoiceShutdown')
os.makedirs(log_dir, exist_ok=True)
log_file = os.path.join(log_dir, 'voice_shutdown_startup.log')

logging.basicConfig(
    filename=log_file,
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)

# Also log to console
console = logging.StreamHandler()
console.setLevel(logging.INFO)
logging.getLogger('').addHandler(console)

class VoiceShutdownStartup:
    def __init__(self):
        self.running = False
        self.recognizer = sr.Recognizer()
        self.microphone = None
        
        # Shutdown commands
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
        
        # Exit commands
        self.exit_commands = [
            "stop voice shutdown",
            "disable voice service",
            "exit voice program",
            "stop listening permanently"
        ]

    def show_notification(self, title, message, timeout=10):
        """Show Windows notification using PowerShell"""
        try:
            # Use PowerShell to show a notification
            powershell_command = f"[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]; $template = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02); $template.GetElementsByTagName('text')[0].AppendChild($template.CreateTextNode('{title}')); $template.GetElementsByTagName('text')[1].AppendChild($template.CreateTextNode('{message}')); $toast = [Windows.UI.Notifications.ToastNotification]::new($template); $notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier('VoiceShutdown'); $notifier.Show($toast); Start-Sleep -Seconds {timeout}"
            os.system(f'powershell -Command "{powershell_command}"')
            logging.info(f"Notification shown: {title} - {message}")
        except Exception as e:
            logging.error(f"Error showing notification: {e}")

    def initialize_microphone(self):
        """Initialize microphone with error handling"""
        max_retries = 3
        for attempt in range(max_retries):
            try:
                self.microphone = sr.Microphone()
                with self.microphone as source:
                    logging.info("Adjusting for ambient noise...")
                    self.recognizer.adjust_for_ambient_noise(source, duration=2)
                
                logging.info("Microphone initialized successfully")
                self.show_notification("Voice Shutdown", "Voice control is now active and listening for commands")
                return True
                
            except Exception as e:
                logging.error(f"Attempt {attempt + 1}/{max_retries} - Failed to initialize microphone: {e}")
                if attempt < max_retries - 1:
                    time.sleep(2)  # Wait before retry
                
        self.show_notification("Voice Shutdown Error", "Failed to initialize microphone. Voice control is not available.")
        return False

    def listen_for_command(self):
        """Listen for voice commands"""
        if not self.microphone:
            return None
            
        try:
            with self.microphone as source:
                # Listen with timeout
                audio = self.recognizer.listen(source, timeout=1, phrase_time_limit=5)
            
            # Recognize speech using Google's speech recognition
            command = self.recognizer.recognize_google(audio).lower()
            logging.info(f"Command received: '{command}'")
            return command
            
        except sr.WaitTimeoutError:
            return None
        except sr.UnknownValueError:
            return None
        except sr.RequestError as e:
            logging.error(f"Error with speech recognition service: {e}")
            return None
        except Exception as e:
            logging.error(f"Unexpected error in listen_for_command: {e}")
            return None

    def shutdown_computer(self, delay=20):
        """Shutdown the computer with a delay and notifications"""
        logging.info(f"SHUTDOWN INITIATED! Computer will shutdown in {delay} seconds")
        try:
            # Show notification using PowerShell
            self.show_notification(
                "VOICE SHUTDOWN ACTIVATED", 
                f"Computer will shutdown in {delay} seconds. Open Command Prompt as admin and run 'shutdown /a' to cancel!",
                timeout=delay
            )
            # Wait for the delay period
            for i in range(delay, 0, -1):
                if i <= 10:
                    logging.info(f"Shutdown in {i} seconds...")
                time.sleep(1)
            logging.info("Executing shutdown command")
            os.system("shutdown /s /t 0")
        except Exception as e:
            logging.error(f"Error during shutdown: {e}")
            return False
        return True

    def process_command(self, command):
        """Process the recognized command"""
        if command is None:
            return True
        
        # Check for shutdown commands
        for shutdown_cmd in self.shutdown_commands:
            if shutdown_cmd in command:
                logging.info(f"Shutdown command recognized: '{command}'")
                
                # Show confirmation notification
                self.show_notification(
                    "Shutdown Command Detected", 
                    f"Recognized: '{command}'. Initiating shutdown sequence...",
                    timeout=5
                )
                
                # Start shutdown with 20-second delay for safety
                shutdown_thread = threading.Thread(target=self.shutdown_computer, args=(20,))
                shutdown_thread.daemon = True
                shutdown_thread.start()
                
                return True
        
        # Check for exit commands
        for exit_cmd in self.exit_commands:
            if exit_cmd in command:
                logging.info(f"Exit command recognized: '{command}'")
                self.show_notification("Voice Shutdown", "Voice control disabled. Goodbye!")
                self.running = False
                return False
        
        return True

    def run(self):
        """Main loop"""
        logging.info("Voice Shutdown Startup Service starting...")
        
        # Wait a bit for system to fully boot
        time.sleep(10)
        
        # Initialize microphone
        if not self.initialize_microphone():
            logging.error("Cannot start without microphone. Exiting.")
            return
        
        self.running = True
        
        try:
            while self.running:
                command = self.listen_for_command()
                if not self.process_command(command):
                    break
                    
        except KeyboardInterrupt:
            logging.info("Program interrupted by user")
        except Exception as e:
            logging.error(f"Error in main loop: {e}")
            self.show_notification("Voice Shutdown Error", f"An error occurred: {e}")
        finally:
            logging.info("Voice Shutdown Startup Service stopped")

if __name__ == "__main__":
    # Check if running as administrator
    try:
        is_admin = ctypes.windll.shell32.IsUserAnAdmin()
        if not is_admin:
            logging.warning("Not running as administrator. Some features may not work properly.")
    except:
        pass
    
    # Create and run the startup service
    service = VoiceShutdownStartup()
    service.run()