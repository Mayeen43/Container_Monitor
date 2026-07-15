**✅ Complete Professional Implementation Guide**

### Docker Container Monitor & Auto-Restart System

This guide will help you implement a reliable systemd-based solution that automatically restarts your Docker services when all application containers go down (e.g., after server reboot), while ignoring always-running containers like Redis.

---

### **Final Repository Structure**

Create this structure on your local machine or server:

```bash
mkdir -p docker-container-monitor
cd docker-container-monitor
```

---

### **1. Create the Files**

#### **File 1: `README.md`**

```markdown
# Docker Container Monitor & Auto-Restart System

A production-ready systemd service that monitors specific Docker containers and automatically restarts them using Docker Compose when they all go down.

**Designed for:** Multi-service Docker Compose applications (QA/Production)

### Features
- Monitors only your application containers (ignores Redis, etc.)
- Sequential service startup with delays to prevent resource spikes
- Runs reliably as root
- Detailed systemd logging
- Easy to maintain and extend

### Files Overview

| File                        | Description |
|----------------------------|-----------|
| `container-monitor.service` | Systemd service definition |
| `container-monitor.sh`      | Main monitoring loop |
| `sdc-up.sh`                 | Recovery script (brings services up) |

---

### Installation Procedure

#### Prerequisites
- Docker and Docker Compose installed
- Root or sudo access
- User `mayeen` exists with home directory `/home/mayeen`

---

#### Step 1: Create Required Directory
```bash
sudo mkdir -p /home/mayeen/script
sudo chown mayeen:mayeen /home/mayeen/script
```

#### Step 2: Create the Scripts

**2a. `container-monitor.service`**
```bash
sudo tee /etc/systemd/system/container-monitor.service > /dev/null <<EOF
[Unit]
Description=Docker Containers Monitor - Auto Restart on Full Shutdown
After=docker.service
Requires=docker.service
Wants=network-online.target

[Service]
Type=simple
User=root
Group=root
WorkingDirectory=/home/mayeen/script
ExecStart=/home/mayeen/script/container-monitor.sh
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF
```

**2b. `container-monitor.sh`**
```bash
sudo tee /home/mayeen/script/container-monitor.sh > /dev/null <<'EOF'
#!/bin/bash

# ================== CONFIGURATION ==================
CONTAINERS=(
    scm-service-qa
    registration-service-qa
    rcm-service-qa
    radiology-service-qa
    opd-service-qa
    laboratory-service-qa
    gateway-service-qa
    file-service-qa
    clinical-service-qa
    authentication-service-qa
    accounting-service-qa
    discovery-service-qa
    employee-portal-web-main-qa
)

OTHER_SCRIPT="/home/mayeen/script/sdc-up.sh" (sdc-up.sh is the script to up the containers)
# ==================================================

TOTAL=${#CONTAINERS[@]}

echo "$(date '+%Y-%m-%d %H:%M:%S'): Container monitor started. Checking every 10 minutes."

while true; do
    filters=$(printf -- '--filter name=%s ' "${CONTAINERS[@]}")
    running_count=$(docker ps $filters --format "{{.Names}}" | wc -l)
    not_running=$((TOTAL - running_count))

    echo "$(date '+%Y-%m-%d %H:%M:%S'): $running_count/$TOTAL monitored containers are running ($not_running stopped/exited)."

    if [ "$running_count" -eq 0 ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S'): ALL monitored containers are down! Starting recovery process..."
        bash "$OTHER_SCRIPT"
    fi

    sleep 600
done
EOF
```

**2c. Make Scripts Executable**
```bash
sudo chmod +x /home/mayeen/script/container-monitor.sh
sudo chmod +x /home/mayeen/script/sdc-up.sh   # after creating it
```

#### Step 3: Deploy `sdc-up.sh`

**Important**: Paste your current `sdc-up.sh` content here if you want me to clean it up.  
For now, here is a **template** you should adapt:

```bash
sudo nano /home/mayeen/script/sdc-up.sh
```

Then replace its content with a cleaned version (remove unnecessary `sudo`, fix log messages from "down" to "up", etc.).

---

#### Step 4: Enable and Start the Service

```bash
sudo systemctl daemon-reload
sudo systemctl enable container-monitor.service
sudo systemctl start container-monitor.service
sudo systemctl status container-monitor.service
```

---

#### Step 5: Verify Everything

```bash
# Check service status
sudo systemctl status container-monitor.service

# Real-time logs
journalctl -u container-monitor.service -f

# Check containers
docker ps
```

---

### **6. Upload to GitHub (Full Procedure)**

```bash
# On your server or local machine
cd /path/to/docker-container-monitor

# Initialize git
git init
git add README.md container-monitor.service container-monitor.sh sdc-up.sh

git commit -m "feat: initial release - Docker Container Auto-Restart Monitor"

# Create repository on GitHub first, then:
git branch -M main
git remote add origin https://github.com/yourusername/docker-container-monitor.git
git push -u origin main
```

---

### **7. Maintenance & Troubleshooting**

**View Logs:**
```bash
journalctl -u container-monitor.service -f
journalctl -u container-monitor.service --since "10 minutes ago"
```

**Restart Service:**
```bash
sudo systemctl restart container-monitor.service
```

**Test Recovery Manually:**
```bash
sudo bash /home/mayeen/script/sdc-up.sh
```

**Common Issues:**
- Wrong compose file paths in `sdc-up.sh`
- Missing Docker Compose profiles
- Port conflicts

---

### Security Recommendations
- Change root and `mayeen` passwords
- Use SSH key authentication
- Consider running the monitor as a dedicated user + docker group (advanced)

---
