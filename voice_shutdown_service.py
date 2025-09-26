import speech_recognition as sr
import os
import sys
import time
import threading
import logging
from datetime import datetime
import servicemanager
import socket
import win32event
import win32service
import win32serviceutil

# Set up logging for service
logging.basicConfig(
    filename='C:\\ProgramData\\VoiceShutdown\\voice_shutdown.log',
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s'
)

class VoiceShutdownService:
    def __init__(self):
        self.running = False
        self.recognizer = sr.Recognizer()
        self.microphone = None
        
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
        
        # Service control commands
        self.service_commands = [
            "stop voice service",
            "disable voice shutdown",
            "stop listening service"
        ]

    def initialize_microphone(self):
        """Initialize microphone with error handling"""
        try:
            self.microphone = sr.Microphone()
            with self.microphone as source:
                self.recognizer.adjust_for_ambient_noise(source, duration=2)
            logging.info("Microphone initialized successfully")
            return True
        except Exception as e:
            logging.error(f"Failed to initialize microphone: {e}")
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
            # Timeout - no speech detected
            return None
        except sr.UnknownValueError:
            # Could not understand audio - don't log this as it's common
            return None
        except sr.RequestError as e:
            logging.error(f"Error with speech recognition service: {e}")
            return None
        except Exception as e:
            logging.error(f"Unexpected error in listen_for_command: {e}")
            return None

    def shutdown_computer(self, delay=15):
        """Shutdown the computer with a delay"""
        logging.info(f"SHUTDOWN INITIATED! Computer will shutdown in {delay} seconds")
        
        try:
            # Create a visible notification (will show in system notifications)
            os.system(f'msg * "VOICE SHUTDOWN: Computer will shutdown in {delay} seconds. Press Ctrl+C in any command prompt to cancel!"')
            
            time.sleep(delay)
            
            logging.info("Executing shutdown command")
            os.system("shutdown /s /t 0")
            
        except Exception as e:
            logging.error(f"Error during shutdown: {e}")
            return False
        
        return True

    def process_command(self, command):
        """Process the recognized command"""
        if command is None:
            return True  # Continue listening
        
        # Check for shutdown commands
        for shutdown_cmd in self.shutdown_commands:
            if shutdown_cmd in command:
                logging.info(f"Shutdown command recognized: '{command}'")
                
                # For service mode, we'll use a shorter confirmation window
                # and rely on the system message for user notification
                self.shutdown_computer(15)  # 15 second delay
                return True
        
        # Check for service control commands
        for service_cmd in self.service_commands:
            if service_cmd in command:
                logging.info(f"Service stop command recognized: '{command}'")
                self.running = False
                return False
        
        return True

    def run_listener(self):
        """Main listening loop"""
        logging.info("Voice Shutdown Service listener started")
        
        # Initialize microphone
        if not self.initialize_microphone():
            logging.error("Failed to initialize microphone. Service will not function.")
            return
        
        self.running = True
        
        try:
            while self.running:
                command = self.listen_for_command()
                if not self.process_command(command):
                    break
                    
        except Exception as e:
            logging.error(f"Error in main listener loop: {e}")
        finally:
            logging.info("Voice Shutdown Service listener stopped")

class VoiceShutdownWindowsService(win32serviceutil.ServiceFramework):
    _svc_name_ = 'VoiceShutdownService'
    _svc_display_name_ = 'Voice Shutdown Service'
    _svc_description_ = 'Service that listens for voice commands to shutdown the computer'

    def __init__(self, args):
        win32serviceutil.ServiceFramework.__init__(self, args)
        self.hWaitStop = win32event.CreateEvent(None, 0, 0, None)
        socket.setdefaulttimeout(60)
        self.voice_service = VoiceShutdownService()

    def SvcStop(self):
        self.ReportServiceStatus(win32service.SERVICE_STOP_PENDING)
        self.voice_service.running = False
        win32event.SetEvent(self.hWaitStop)
        logging.info("Voice Shutdown Service stopped")

    def SvcDoRun(self):
        servicemanager.LogMsg(servicemanager.EVENTLOG_INFORMATION_TYPE,
                             servicemanager.PYS_SERVICE_STARTED,
                             (self._svc_name_, ''))
        
        logging.info("Voice Shutdown Service started")
        
        # Start the voice listener in a separate thread
        listener_thread = threading.Thread(target=self.voice_service.run_listener)
        listener_thread.daemon = True
        listener_thread.start()
        
        # Wait for stop signal
        win32event.WaitForSingleObject(self.hWaitStop, win32event.INFINITE)

if __name__ == '__main__':
    if len(sys.argv) == 1:
        servicemanager.Initialize()
        servicemanager.PrepareToHostSingle(VoiceShutdownWindowsService)
        servicemanager.StartServiceCtrlDispatcher()
    else:
        win32serviceutil.HandleCommandLine(VoiceShutdownWindowsService)