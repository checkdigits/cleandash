unit modules.serverconstants;

interface

resourcestring

  sStartingServer = '🟢 Starting HTTP Server on port %d';
  sPortInUse = '❌ Error: Port %s already in use';
  sPortSet = '🌐Port set to %s';
  sServerRunning = '✅ The Server is already running';

  sStoppingServer = '🛑 Stopping Server';
  sServerStopped = '🔴 Server Stopped';
  sServerNotRunning = '⚠ The Server is not running';
  sInvalidCommand = '❌ Error: Invalid Command';
  sIndyVersion = 'ℹ ️Indy Version: ';
  sActive = '✅ Active: ';
  sPort = '🌐 Port: ';
  sSessionID = '🍪 Session ID CookieName: ';
  sCommands = '''
      Enter a Command:

       🔸 "start" to start the server
       🔸 "stop" to stop the server
       🔸 "set port" to change the default port
       🔸 "status" for Server status
       🔸 "help" to show commands
       🔸 "exit" to close the application
      ''';

  sWelcomeText = '''

  .oooooo.   oooo                                       oooooooooo.                      oooo
 d8P'  `Y8b  `888                                       `888'   `Y8b                     `888
888           888   .ooooo.   .oooo.   ooo. .oo.         888      888  .oooo.    .oooo.o  888 .oo.
888           888  d88' `88b `P  )88b  `888P"Y88b        888      888 `P  )88b  d88(  "8  888P"Y88b
888           888  888ooo888  .oP"888   888   888        888      888  .oP"888  `"Y88b.   888   888
`88b    ooo   888  888    .o d8(  888   888   888        888     d88' d8(  888  o.  )88b  888   888
 `Y8bood8P'  o888o `Y8bod8P' `Y888""8o o888o o888o      o888bood8P'   `Y888""8o 8""888P' o888o o888o

  Embarcadero RAD Studio WebStencils Demo


''';

  sServerReady = 'Ready! Access http://localhost:%d in your browser';

const
  cArrow = #10 + '➡  ';
  cCommandStart = 'start';
  cCommandStop = 'stop';
  cCommandStatus = 'status';
  cCommandHelp = 'help';
  cCommandSetPort = 'set port';
  cCommandExit = 'exit';


implementation

end.
