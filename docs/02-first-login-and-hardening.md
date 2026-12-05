# 2. First login and hardening

## 2.1 Make an SSH key on your laptop (once)

Windows (PowerShell), macOS or Linux terminal:

```bash
ssh-keygen -t ed25519 -C "my-laptop"
```

Press Enter for the default location; a passphrase is recommended. Your **public** key is in
`~/.ssh/id_ed25519.pub` (Windows: `C:\Users\<you>\.ssh\id_ed25519.pub`). Never share the file without `.pub`.

## 2.2 First login

```bash
ssh root@<YOUR_VPS_IP>
```

Type `yes` for the host fingerprint, then the root password from the provider's e-mail (or nothing if you gave the
key while ordering).

Copy your key to the server if you did not add it while ordering (run this **on your laptop**):

```bash
# macOS / Linux
ssh-copy-id root@<YOUR_VPS_IP>
# Windows PowerShell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh root@<YOUR_VPS_IP> "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

Add a shortcut to `~/.ssh/config` on your laptop so you can just type `ssh myvps`:

```
Host myvps
    HostName <YOUR_VPS_IP>
    User root
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
```

## 2.3 Harden the server (10 minutes)

Run on the VPS **after** you checked that key login works (open a second terminal and try `ssh myvps`):

```bash
apt update && apt -y full-upgrade
timedatectl set-timezone Europe/Berlin         # your time zone (list: timedatectl list-timezones)

# keys only, no passwords
sed -i 's/^#\?PasswordAuthentication .*/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#\?PermitRootLogin .*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config
systemctl restart ssh

# firewall: only SSH in
apt -y install ufw fail2ban unattended-upgrades
ufw allow OpenSSH && ufw --force enable
systemctl enable --now fail2ban

# swap (helps a lot on 4–8 GB machines)
fallocate -l 4G /swapfile && chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
echo '/swapfile none swap sw 0 0' >> /etc/fstab
```

Nothing else needs an open port: Remote Control and GitHub are **outgoing** connections.

### Root or a separate user?

Running as `root` is simplest ( all paths in the scripts use `$HOME`, so they work for any user).
A separate user limits the damage if the agent does something wrong — recommended if the server holds anything else:

```bash
adduser --disabled-password --gecos "" agent
mkdir -p /home/agent/.ssh && cp ~/.ssh/authorized_keys /home/agent/.ssh/ && chown -R agent:agent /home/agent/.ssh
# log in as that user from now on:  ssh agent@<YOUR_VPS_IP>
```

The bootstrap script needs `sudo`/root once for `apt` and `/usr/local`; everything else runs as the user.
If you use the `agent` user, run `bootstrap.sh` as root and then `new-project.sh` as `agent` (see step 6).

Next: [3. Install everything](03-install.md)
