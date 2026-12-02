# My DevOps Website: CI/CD with Jenkins on AWS EC2

When I push code to GitHub, Jenkins automatically deploys my website to an AWS EC2 server.

```
 VS Code  ──push──►  GitHub  ──webhook──►  Jenkins  ──copy──►  Nginx  ──►  Browser
(write code)        (stores code)         (on EC2)            (on EC2)     (users)
```

## Project files

| File | What it does |
|------|--------------|
| `website/index.html` | The web page |
| `website/style.css` | Colors and layout of the web page |
| `Jenkinsfile` | The pipeline steps Jenkins runs: check, deploy, test |
| `setup-server.sh` | Installs Nginx, Java and Jenkins on the EC2 server |
| `.gitattributes` | Keeps Linux line endings so the scripts work on Linux |

---

## What you need

- An AWS account
- A GitHub account
- [Git](https://git-scm.com/downloads) and [VS Code](https://code.visualstudio.com/) installed on your laptop

---

## Step 1: Put the code on GitHub

1. On GitHub, click **New repository**. Name it `my-devops-website`, choose **Public**, and do **not** add a README. Click **Create repository**.
2. Open this folder in VS Code (**File → Open Folder**).
3. Open the terminal (**Terminal → New Terminal**) and run these commands. Replace `YOUR-USERNAME` with your GitHub username.

```bash
git init
git add .
git commit -m "First version of my website"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/Jenkin-AWS-Deploayment.git
git push -u origin main
```

Refresh the GitHub page. Your files should be there.

---

## Step 2: Launch the EC2 server

In the AWS Console, go to **EC2 → Launch instance** and fill in:

| Setting | Value |
|---------|-------|
| Name | `jenkins-server` |
| OS image (AMI) | **Ubuntu Server 24.04 LTS** |
| Instance type | **t3.small** (recommended). `t3.micro` is free tier, but Jenkins will be slow on it. |
| Key pair | Create a new one and download the `.pem` file |
| Network settings → Edit | Allow **SSH (22)**, **HTTP (80)** and **Custom TCP 8080** (for Jenkins), all from **Anywhere (0.0.0.0/0)** |
| Storage | 15 GB |
| Advanced details → **User data** | Copy everything in `setup-server.sh` and paste it here |

Click **Launch instance**. Then **wait about 5 minutes**: the setup script is installing everything.

Copy the server's **Public IPv4 address** from the instance page. Below it is called `YOUR-IP`.

---

## Step 3: Check that the server is ready

- Open `http://YOUR-IP` and you should see **"Welcome to nginx!"**
- Open `http://YOUR-IP:8080` and you should see **"Unlock Jenkins"**

If they don't load yet, wait 2 more minutes and refresh.

---

## Step 4: Set up Jenkins

1. You need the first-time password. In the AWS Console, select your instance and click **Connect → EC2 Instance Connect → Connect**. A terminal opens in your browser. Run:
   ```bash
   sudo cat /var/lib/jenkins/secrets/initialAdminPassword
   ```
2. Copy the password and paste it into the Jenkins page.
3. Click **Install suggested plugins** and wait.
4. Create your admin user, then click **Save and Finish** and **Start using Jenkins**.

---

## Step 5: Create the pipeline job

1. In Jenkins, click **New Item**. Name it `website-pipeline`, choose **Pipeline**, and click **OK**.
2. Under **Triggers**, tick **GitHub hook trigger for GITScm polling**.
3. Under **Pipeline**, set:
   - Definition: **Pipeline script from SCM**
   - SCM: **Git**
   - Repository URL: `https://github.com/YOUR-USERNAME/my-devops-website.git`
   - Branch Specifier: `*/main`
   - Script Path: `Jenkinsfile`
4. Click **Save**, then **Build Now**.
5. When the build turns green, open `http://YOUR-IP`. **Your website is live!**

---

## Step 6: Make it automatic (GitHub webhook)

1. On GitHub, open your repo and go to **Settings → Webhooks → Add webhook**.
2. Fill in:
   - Payload URL: `http://YOUR-IP:8080/github-webhook/` (keep the `/` at the end)
   - Content type: `application/json`
   - Which events: **Just the push event**
3. Click **Add webhook**. After a few seconds, a green tick ✔ should appear next to it.

---

## Step 7: Test the full CI/CD flow

1. In VS Code, open `website/index.html` and change `Version 1` to `Version 2`.
2. Push the change:
   ```bash
   git add .
   git commit -m "Update to version 2"
   git push
   ```
3. Watch Jenkins: a new build starts by itself.
4. Refresh `http://YOUR-IP` and you'll see **Version 2**. 🎉

---

## If something goes wrong

| Problem | Fix |
|---------|-----|
| Website or Jenkins page doesn't open | Check that the Security Group allows ports 80 and 8080. Wait a few minutes after launch. |
| Jenkins is very slow or crashes | Use a `t3.small` server instead of `t3.micro`. |
| Build fails at **Deploy** with "Permission denied" | Connect to the server and run `sudo chown -R jenkins:jenkins /var/www/html` |
| Webhook shows a red ✖ | Check that the Payload URL ends with `/github-webhook/` and that port 8080 is open. |
| Builds don't start after a push | Check that the trigger box from Step 5.2 is ticked, and run **Build Now** once by hand. |
| Everything stopped after restarting the server | The Public IP changes after a stop/start. Use the new IP and update the webhook URL. |
| Want to see whether the setup script worked | Run `sudo cat /var/log/cloud-init-output.log` on the server. |

---

## ⚠️ Save money

When you're done practising, go to **EC2 → Instances**, select your instance and choose **Instance state → Terminate**. A running server costs money.

---

## How to explain this project in an interview

> "I built a CI/CD pipeline for a static website. I write code in VS Code and push it to GitHub. A GitHub webhook triggers a Jenkins pipeline running on an AWS EC2 Ubuntu server. The pipeline has three stages: it checks the files, deploys them to the Nginx web root, and tests the site with curl. I used EC2 user data to install Nginx, Java and Jenkins automatically, and Security Groups to open ports 22, 80 and 8080."
