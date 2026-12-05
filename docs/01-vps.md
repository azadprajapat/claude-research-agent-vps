# 1. Buy a VPS

A VPS (virtual private server) is a small Linux computer in a data centre that is always on. The agent lives there,
so it keeps working when your laptop is closed.

## Recommended: Contabo

A **Contabo Cloud VPS** in the EU is a good default; one machine comfortably runs two or three agents:

| | |
|---|---|
| Provider | [Contabo](https://contabo.com/en/vps/) (German company, EU data centres) |
| Plan | the entry Cloud VPS plan with **4 vCPU, 8 GB RAM, ~75–100 GB SSD/NVMe** |
| OS | **Ubuntu 24.04 LTS** |
| Region | EU (Germany) — pick the one closest to you |
| Price | roughly €5–8 / month (check the site; cheaper with a 6- or 12-month term, there is sometimes a one-time setup fee on monthly terms) |

Why Contabo: lots of RAM and disk per euro, which is exactly what Lean + Mathlib (≈ 8 GB on disk) and density-matrix
numerics need. The CPU is slower than on pricier providers, which does not matter for an agent that mostly waits on
the model.

### Ordering on Contabo, step by step

1. Go to <https://contabo.com/en/vps/> and choose the Cloud VPS with 4 vCPU / 8 GB RAM.
2. **Term:** 1 month to try it out, or longer to save money.
3. **Region:** European Union (or the closest to you).
4. **Image:** *Ubuntu 24.04*. (Not a "panel"/app image.)
5. **Login:** set a strong root password **and** paste your SSH public key if the form offers it (see
   [step 2](02-first-login-and-hardening.md) for how to make one). You can add the key later too.
6. Storage type: either is fine. Extra add-ons (backups, private networking, more IPs) are not needed.
7. Pay. Activation usually takes from a few minutes to a few hours. You get an e-mail with the **IP address** and the
   login details. The Contabo *Customer Control Panel* (my.contabo.com) lets you reboot, reinstall or open a VNC
   console if you ever lock yourself out of SSH.

## Alternatives (all work the same way)

| Provider | Comparable plan | Notes |
|---|---|---|
| [Hetzner Cloud](https://www.hetzner.com/cloud) | 4 vCPU / 8 GB (shared) | Fast, very reliable, EU + US, hourly billing |
| [DigitalOcean](https://www.digitalocean.com/) | 4 GB+ droplet | Easy UI, more expensive per GB |
| [OVHcloud VPS](https://www.ovhcloud.com/en/vps/) | 4–8 GB | EU, cheap |
| University / lab server | — | Fine if you can install software and run cron; ask your IT first |

**Minimum** that still works: 2 vCPU, 4 GB RAM, 50 GB disk (Lean checks become slow; keep numerics small).
Do **not** use a 1 GB machine: Claude Code + Python + Lean will run out of memory.

## Costs overview

| Item | Cost |
|---|---|
| VPS | ≈ €5–10 / month |
| Claude subscription | Pro or Max (Max recommended: every run is a long Opus session) |
| GitHub | free (private repos are free) |

Next: [2. First login and hardening](02-first-login-and-hardening.md)
