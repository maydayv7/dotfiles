### Credentials

The [secrets module](./_module.nix) uses [nix-secrets](https://github.com/unnamed-systems/nix-secrets/) for host and user secrets.

| Scope             | Public file in `secrets/keys/`     | Private file on device                        |
| ----------------- | ---------------------------------- | --------------------------------------------- |
| Host secrets      | `HOST.age.pub`                     | `/var/lib/nix-secrets/identities.txt`         |
| SSH server        | Verify host fingerprint separately | `/etc/ssh/ssh_key`                            |
| Personal secrets  | `USER.age.pub`                     | `$XDG_CONFIG_HOME/nix-secrets/identities.txt` |
| Personal SSH keys | `USER.ssh.pub`                     | `~/.ssh/id_mldsa44_ed25519`                   |

Create each age identity with `nix-secrets keygen -o identities.txt`.
Export its public recipient with `age-keygen -y identities.txt`.  
Use OpenSSH `mldsa44-ed25519` keys, with a passphrase for personal keys and a separate unattended key for each SSH server.

#### Host setup

Give each host its own age identity.  
Create `hosts/HOST/passwords/root` and one `hosts/HOST/passwords/USER` for each user account.
Each secret must hold a freshly salted password **hash** generated with `mkpasswd -m yescrypt`.

#### User setup

Import `homeManager.secrets` for accounts that use personal secrets.
Declare their files under `users/USER/`.

#### Commands

Use `os secret` for secrets management.
Use the full declared secret name without `.enc`.

```sh
os secret list
os secret create "hosts/$(uname -n)/passwords/$USER"
os secret update "hosts/$(uname -n)/passwords/root" /path/to/identities.txt
```

Before using `os secret create`, declare the secret under `security.nix-secrets.secrets` in the configuration.
