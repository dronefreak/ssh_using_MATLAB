function channel = sshfrommatlab_key_auth(userName, hostName, privateKeyPath, passphrase)
%SSHFROMMATLAB_KEY_AUTH connects Matlab to a remote computer via a secure shell using key-based authentication
%
% CONN = SSHFROMMATLAB_KEY_AUTH(USERNAME, HOSTNAME, PRIVATEKEYPATH, PASSPHRASE)
%
% Inputs:
%   USERNAME is the user name required for the remote machine
%   HOSTNAME is the name of the remote machine
%   PRIVATEKEYPATH is the path to the private key file (optional if empty or not provided)
%   PASSPHRASE is the passphrase for the private key (optional if empty or not provided)
%
% Outputs:
%   CONN is a Java ch.ethz.ssh2.Connection object

%  Invocation checks
  if nargin < 2
    error('Error: SSHFROMMATLAB_KEY_AUTH requires at least 2 input arguments (username and hostname)...');
  end
  if ~ischar(userName) || ~ischar(hostName)
    error(['Error: SSHFROMMATLAB_KEY_AUTH requires username and hostname ',...
      'to be strings...']);
  end

% Handle optional parameters
  if nargin < 3
    privateKeyPath = '';
  end
  if nargin < 4
    passphrase = '';
  end
  
  if ~ischar(privateKeyPath) || ~ischar(passphrase)
    error(['Error: SSHFROMMATLAB_KEY_AUTH requires private key path and passphrase ',...
      'to be strings...']);
  end

%  Build the connection using the Ganymed SSH2 package
  try
    import ch.ethz.ssh2.*;
    try
      channel = Connection(hostName);
      channel.connect();
      fprintf('Connected to %s\n', hostName);
    catch ME
      error(['Error: SSHFROMMATLAB_KEY_AUTH could not connect to the'...
        ' remote machine %s. Details: %s'], hostName, ME.message);
    end
  catch ME
    error('Error: SSHFROMMATLAB_KEY_AUTH could not find the SSH2 java package. Details: %s', ME.message);
  end

%  Check the authentication for login...
  isAuthenticated = false;
  
  % Try key-based authentication first if key is provided
  if ~isempty(privateKeyPath) && exist(privateKeyPath, 'file')
    try
      if isempty(passphrase)
        isAuthenticated = channel.authenticateWithPublicKey(userName, privateKeyPath);
      else
        isAuthenticated = channel.authenticateWithPublicKey(userName, privateKeyPath, passphrase);
      end
    catch ME
      fprintf('Warning: Key-based authentication failed. Trying password authentication. Details: %s\n', ME.message);
    end
  end
  
  % If key authentication failed or wasn't attempted, try password authentication
  if ~isAuthenticated
    fprintf('Key-based authentication failed or not provided. You may need to use password authentication.\n');
    error(['Error: SSHFROMMATLAB_KEY_AUTH could not authenticate the',...
      ' SSH connection with the provided key.']);
  end