function status = sftpfrommatlab(userName, hostName, password, localfilename, remotefilename)
%SFTPFROMMATLAB connects Matlab to a remote computer and uploads
%a file using the SFTP protocol
%
% STATUS = SFTPFROMMATLAB(USERNAME, HOSTNAME, PASSWORD, LOCALFILENAME, REMOTEFILENAME)
%
% Inputs:
%   USERNAME is the user name required for the remote machine
%   HOSTNAME is the name of the remote machine
%   PASSWORD is the password for the account USERNAME@HOSTNAME
%   LOCALFILENAME is the fully qualified path of the filename to be uploaded
%   REMOTEFILENAME is the fully qualified path where the file will be
%   stored at the remote computer
%
% Outputs:
%   STATUS is a boolean indicating success (true) or failure (false)

import ch.ethz.ssh2.SFTPv3Client;
import ch.ethz.ssh2.Connection;
%
%  Invocation checks
  if nargin ~= 5
    error('Error: SFTPFROMMATLAB requires 5 input arguments...');
  end
  if ~ischar(userName) || ~ischar(hostName) || ~ischar(password) || ~ischar(localfilename) || ~ischar(remotefilename)
    error(['Error: SFTPFROMMATLAB requires all input ',...
      'arguments to be strings...']);
  end

%Set up the connection with the remote server
try
    channel = Connection(hostName);
    channel.connect();
catch ME
    error(['Error: SFTPFROMMATLAB could not connect to the'...
    ' remote machine %s. Details: %s'], hostName, ME.message);
end 

%  Check the authentication for login...
isAuthenticated = channel.authenticateWithPassword(userName, password);
if ~isAuthenticated
    error(['Error: SFTPFROMMATLAB could not authenticate the',...
        ' SSH connection...']);  
end

%Open SFTP session and upload file
try
    sftpcl = SFTPv3Client(channel);
    
    % Open the local file for reading
    fid = fopen(localfilename, 'r', 'b');
    if fid < 0
        error(['Error: SFTPFROMMATLAB could not open local file ', localfilename]);
    end
    
    % Create the remote file
    remoteHandle = sftpcl.createFile(remotefilename);
    
    % Read and upload the file in chunks
    chunkSize = 32768; % 32KB chunks for better performance
    totalBytes = 0;
    
    while true
        % Read a chunk from the local file
        data = fread(fid, chunkSize, 'uint8');
        bytesToWrite = length(data);
        
        if bytesToWrite == 0
            break; % End of file
        end
        
        % Write the chunk to the remote file
        sftpcl.write(remoteHandle, totalBytes, data, 0, bytesToWrite);
        totalBytes = totalBytes + bytesToWrite;
    end
    
    % Close handles
    fclose(fid);
    sftpcl.closeFile(remoteHandle);
    sftpcl.close();
    channel.close();
    
    fprintf('Successfully uploaded %d bytes from %s to %s:%s\n', ...
        totalBytes, localfilename, hostName, remotefilename);
    status = true;
    
catch ME
    % Ensure cleanup in case of error
    try
        if exist('remoteHandle', 'var')
            sftpcl.closeFile(remoteHandle);
        end
        if exist('sftpcl', 'var')
            sftpcl.close();
        end
        if exist('channel', 'var')
            channel.close();
        end
    catch
        % Ignore cleanup errors
    end
    
    error(['Error: SFTPFROMMATLAB failed to upload file. Details: %s'], ME.message);
end  

