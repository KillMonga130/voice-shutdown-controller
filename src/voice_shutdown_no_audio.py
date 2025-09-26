import os
import sys
import time
import logging
from datetime import datetime
import threading
import json

# Try to import speech recognition with fallback
try:
    import speech_recognition as sr
    SPEECH_RECOGNITION_AVAILABLE = True
except ImportError:
    SPEECH_RECOGNITION_AVAILABLE = False
    print("Warning: speech_recognition not available. Using Windows Speech API fallback.")

# Try Windows Speech Platform API as fallback
try:
    import win32com.client
    WINDOWS_SPEECH_AVAILABLE = True
except ImportError:
    WINDOWS_SPEECH_AVAILABLE = False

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

class WindowsSpeechRecognizer:
    """Fallback speech recognizer using Windows Speech API"""
    
    def __init__(self):
        self.is_initialized = False
        self.speech_context = None
        self.recognizer = None
        
    def initialize(self):
        try:
            if not WINDOWS_SPEECH_AVAILABLE:
                return False
                
            # Initialize Windows Speech API
            self.speech_context = win32com.client.Dispatch("SAPI.SpVoice")
            self.recognizer = win32com.client.Dispatch("SAPI.SpSharedRecoContext")
            
            # Set up grammar for our commands
            grammar = self.recognizer.CreateGrammar(0)
            rule = grammar.Rules.Add("Commands", 1)
            
            # Add shutdown commands
            shutdown_commands = [
                "shutdown computer", "shut down computer", "shutdown pc", "shut down pc",
                "turn off computer", "power off", "shutdown now", "shut down now"
            ]
            
            for cmd in shutdown_commands:
                rule.InitialState.AddWordTransition(None, cmd)
            
            grammar.Rules.Commit()
            grammar.CmdSetRuleState("Commands", 1)
            grammar.Rules.Commit()
            
            self.is_initialized = True
            logging.info("Windows Speech API initialized successfully")
            return True
            
        except Exception as e:
            logging.error(f"Failed to initialize Windows Speech API: {e}")
            return False
    
    def listen(self):
        """Listen for speech using Windows API"""
        if not self.is_initialized:
            return None
            
        try:
            # This is a simplified implementation - Windows Speech API
            # would require more complex event handling for continuous listening
            return None
        except Exception as e:
            logging.error(f"Error in Windows speech recognition: {e}")
            return None

class VoiceShutdownStartupNoAudio:
    """Version that works without PyAudio dependency"""
    
    def __init__(self):
        self.running = False
        self.recognizer = None
        self.microphone = None
        self.windows_speech = None
        
        # Shutdown commands
        self.shutdown_commands = [
            "shutdown computer", "shut down computer", "shutdown pc", "shut down pc",
            "turn off computer", "power off", "shutdown now", "shut down now"
        ]
        
        # Exit commands
        self.exit_commands = [
            "stop voice shutdown", "disable voice service",
            "exit voice program", "stop listening permanently"
        ]

    def show_notification(self, title, message, timeout=10):
        """Show Windows notification without requiring win10toast"""
        try:
            # Try win10toast first
            import win10toast
            toaster = win10toast.ToastNotifier()
            toaster.show_toast(title, message, duration=timeout, threaded=True)
            logging.info(f"Toast notification: {title} - {message}")
        except ImportError:
            # Fallback to system message
            try:
                os.system(f'msg * "{title}: {message}"')
                logging.info(f"System message: {title} - {message}")
            except Exception as e:
                logging.error(f"Failed to show notification: {e}")
        except Exception as e:
            logging.error(f"Error showing toast notification: {e}")
            try:
                os.system(f'msg * "{title}: {message}"')
            except:
                pass

    def initialize_speech_recognition(self):
        """Initialize speech recognition with multiple fallback options"""
        # Try Google Speech Recognition first
        if SPEECH_RECOGNITION_AVAILABLE:
            try:
                self.recognizer = sr.Recognizer()
                
                # Try to initialize microphone
                try:
                    self.microphone = sr.Microphone()
                    with self.microphone as source:
                        logging.info("Adjusting for ambient noise...")
                        self.recognizer.adjust_for_ambient_noise(source, duration=2)
                    
                    logging.info("Google Speech Recognition initialized successfully")
                    self.show_notification("Voice Shutdown", "Google Speech Recognition active - listening for commands")
                    return True
                    
                except Exception as mic_error:
                    logging.error(f"Microphone initialization failed: {mic_error}")
                    # Continue to try Windows Speech API
                    
            except Exception as e:
                logging.error(f"Google Speech Recognition setup failed: {e}")
        
        # Try Windows Speech API as fallback
        if WINDOWS_SPEECH_AVAILABLE:
            logging.info("Trying Windows Speech API as fallback...")
            self.windows_speech = WindowsSpeechRecognizer()
            if self.windows_speech.initialize():
                self.show_notification("Voice Shutdown", "Windows Speech API active - limited functionality")
                return True
        
        # If both fail, offer keyboard shortcut mode
        logging.error("No speech recognition available. Offering keyboard shortcut mode.")
        self.show_notification(
            "Voice Shutdown - No Microphone", 
            "Speech recognition unavailable. Create file 'C:\\ProgramData\\VoiceShutdown\\shutdown_now.txt' to trigger shutdown."
        )
        return "file_mode"

    def listen_for_command(self):
        """Listen for commands using available method"""
        if self.microphone and self.recognizer:
            # Use Google Speech Recognition
            try:
                with self.microphone as source:
                    audio = self.recognizer.listen(source, timeout=1, phrase_time_limit=5)
                command = self.recognizer.recognize_google(audio).lower()
                logging.info(f"Command received: '{command}'")
                return command
                
            except sr.WaitTimeoutError:
                return None
            except sr.UnknownValueError:
                return None
            except sr.RequestError as e:
                logging.error(f"Google Speech Recognition error: {e}")
                return None
            except Exception as e:
                logging.error(f"Unexpected error in speech recognition: {e}")
                return None
        
        elif self.windows_speech and self.windows_speech.is_initialized:
            # Use Windows Speech API
            return self.windows_speech.listen()
        
        else:
            # File-based mode - check for trigger file
            trigger_file = os.path.join(log_dir, 'shutdown_now.txt')
            if os.path.exists(trigger_file):
                try:
                    with open(trigger_file, 'r') as f:
                        command = f.read().strip().lower()
                    os.remove(trigger_file)  # Remove after reading
                    logging.info(f"File command received: '{command}'")
                    return command if command else "shutdown computer"
                except Exception as e:
                    logging.error(f"Error reading trigger file: {e}")
                    return None
            
            time.sleep(2)  # Check every 2 seconds in file mode
            return None

    def shutdown_computer(self, delay=20):
        """Shutdown with enhanced notifications"""
        logging.info(f"SHUTDOWN INITIATED! Computer will shutdown in {delay} seconds")
        
        try:
            # Multiple notification methods
            self.show_notification(
                "VOICE SHUTDOWN ACTIVATED", 
                f"Computer shutting down in {delay} seconds! Run 'shutdown /a' to cancel!",
                timeout=delay
            )
            
            # Also create cancel instruction file
            cancel_file = os.path.join(log_dir, 'how_to_cancel.txt')
            with open(cancel_file, 'w') as f:
                f.write("To cancel shutdown:\n")
                f.write("1. Open Command Prompt as Administrator\n")
                f.write("2. Type: shutdown /a\n")
                f.write("3. Press Enter\n\n")
                f.write("Or open PowerShell as Admin and run: shutdown /a")
            
            # Countdown with periodic notifications
            for i in range(delay, 0, -1):
                if i in [15, 10, 5, 3, 2, 1]:
                    logging.info(f"Shutdown in {i} seconds...")
                    if i <= 5:
                        os.system(f'msg * "SHUTDOWN IN {i} SECONDS! Run \'shutdown /a\' to cancel!"')
                time.sleep(1)
            
            logging.info("Executing shutdown command")
            os.system("shutdown /s /t 0")
            
        except Exception as e:
            logging.error(f"Error during shutdown: {e}")
            return False
        
        return True

    def process_command(self, command):
        """Process recognized commands"""
        if command is None:
            return True
        
        # Check for shutdown commands
        for shutdown_cmd in self.shutdown_commands:
            if shutdown_cmd in command:
                logging.info(f"Shutdown command recognized: '{command}'")
                self.show_notification(
                    "Shutdown Command Detected", 
                    f"Recognized: '{command}'. Initiating shutdown...",
                    timeout=5
                )
                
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
        """Main execution loop"""
        logging.info("Voice Shutdown Startup Service (No Audio Dependency) starting...")
        
        # Wait for system to boot
        time.sleep(10)
        
        # Initialize speech recognition
        init_result = self.initialize_speech_recognition()
        if init_result == "file_mode":
            logging.info("Running in file trigger mode")
        elif not init_result:
            logging.error("No speech recognition method available. Creating help file.")
            help_file = os.path.join(log_dir, 'voice_shutdown_help.txt')
            with open(help_file, 'w') as f:
                f.write("Voice Shutdown Controller - Help\n")
                f.write("================================\n\n")
                f.write("Speech recognition is not available on this system.\n\n")
                f.write("To trigger shutdown manually:\n")
                f.write("1. Create a file: C:\\ProgramData\\VoiceShutdown\\shutdown_now.txt\n")
                f.write("2. The program will detect it and initiate shutdown\n\n")
                f.write("To stop the service:\n")
                f.write("1. Run: schtasks /delete /tn VoiceShutdownService /f\n")
                f.write("2. Or use the desktop shortcut 'Disable Voice Shutdown'\n")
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
            self.show_notification("Voice Shutdown Error", f"Service error: {e}")
        finally:
            logging.info("Voice Shutdown Service stopped")

if __name__ == "__main__":
    service = VoiceShutdownStartupNoAudio()
    service.run()