function status = scptomatlab(userName, hostName, password, localFolder, remotefilename)
%SCPTOMATLAB connects Matlab to a remote computer and downloads
%a file using the SCP protocol
%
% STATUS = SCPTOMATLAB(USERNAME, HOSTNAME, PASSWORD, LOCALFOLDER, REMOTEFILENAME)
%
% Inputs:
%   USERNAME is the user name required for the remote machine
%   HOSTNAME is the name of the remote machine
%   PASSWORD is the password for the account USERNAME@HOSTNAME
%   LOCALFOLDER is the fully qualified path of the folder to copy the file
%   to
%   REMOTEFILENAME is the fully qualified path where the file will be
%   stored at the remote computer
%
% Outputs:
%   STATUS is a boolean indicating success (true) or failure (false)

import ch.ethz.ssh2.SCPClient;
import ch.ethz.ssh2.Connection;

%  Invocation checks
  if nargin ~= 5
    error('Error: SCPTOMATLAB requires 5 input arguments...');
  end
  if ~ischar(userName) || ~ischar(hostName) || ~ischar(password) || ~ischar(localFolder) || ~ischar(remotefilename)
    error(['Error: SCPTOMATLAB requires all input ',...
      'arguments to be strings...']);
  end

%Set up the connection with the remote server
try
    channel = Connection(hostName);
    channel.connect();
catch ME
    error(['Error: SCPTOMATLAB could not connect to the'...
    ' remote machine %s. Details: %s'], hostName, ME.message);
end 

%  Check the authentication for login...
isAuthenticated = channel.authenticateWithPassword(userName, password);
if ~isAuthenticated
    error(['Error: SCPTOMATLAB could not authenticate the',...
        ' SSH connection...']);  
end

%Open SCP session and download file
try
    scpClient = SCPClient(channel);
    
    % Extract filename from remote path for local saving
    [~, ~, localFileName] = fileparts(remotefilename);
    localFilePath = fullfile(localFolder, localFileName);
    
    scpClient.get(remotefilename, localFilePath);
    fprintf('Successfully downloaded file from %s:%s to %s\n', ...
        hostName, remotefilename, localFilePath);
    
    channel.close();
    status = true;
    
catch ME
    % Ensure cleanup in case of error
    try
        if exist('channel', 'var')
            channel.close();
        end
    catch
        % Ignore cleanup errors
    end
    
    error(['Error: SCPTOMATLAB failed to download file. Details: %s'], ME.message);
end  

