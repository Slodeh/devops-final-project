# DevOps Final Project - Kubernetes Deployment

## Author
Ahmed Odeh

## Project Overview
This project demonstrates a Spring Boot application connected
to a MySQL database and deployed using Kubernetes and Minikube.
Jenkins automates the build process and uploads the generated
JAR file to Nexus Repository.

## GitHub Repository
https://github.com/Slodeh/devops-final-project

## Prerequisites
- Docker Desktop
- Minikube
- kubectl
- Git and Git Bash
- Java JDK 17 or later
- Maven Wrapper (included)

## Automated Deployment
Start Docker Desktop, then run the following command in Git Bash:

    bash deploy.sh

On Windows PowerShell:

    & "C:\Program Files\Git\bin\bash.exe" ./deploy.sh

The script checks the required files, starts Minikube if needed,
builds the application and Docker image, applies the Kubernetes
configurations, and verifies the deployments.

Allow approximately 6 GB of memory for Minikube.

## Manual Deployment

    minikube start --driver=docker --cpus=4 --memory=6144
    kubectl create namespace devops-final

### Jenkins Deployment
    kubectl apply -f jenkins-deployment.yaml -n devops-final
    kubectl get deployment jenkins -n devops-final
    kubectl get pods -n devops-final

### Nexus Deployment
    kubectl apply -f nexus-deployment.yaml -n devops-final
    kubectl get deployment nexus -n devops-final

### MySQL ConfigMap
    kubectl apply -f mysql-configmap.yaml -n devops-final
    kubectl get configmap -n devops-final

### Persistent Volume
    kubectl apply -f pv.yaml
    kubectl get pv

### Persistent Volume Claim
    kubectl apply -f pvc.yaml -n devops-final
    kubectl get pvc -n devops-final

### MySQL Deployment
    kubectl apply -f mysql-deployment.yaml -n devops-final
    kubectl get deployment mysql -n devops-final

### Kubernetes Services
    kubectl apply -f service.yaml -n devops-final
    kubectl get services -n devops-final
    kubectl get endpointslices -n devops-final

### Build Docker Image
    ./mvnw -B clean package
    docker build -t devops-hello-world:1.0 .
    minikube image load devops-hello-world:1.0

### Web Application Deployment
    kubectl apply -f webapp-deployment.yaml -n devops-final
    kubectl get deployment webapp -n devops-final

## Accessing Applications

Run each port-forward command in a separate terminal.

    kubectl port-forward deployment/jenkins 8081:8080 -n devops-final
    kubectl port-forward deployment/nexus 8082:8081 -n devops-final
    kubectl port-forward service/webapp 8083:8080 -n devops-final

- Jenkins: http://localhost:8081
- Nexus: http://localhost:8082
- Web Application: http://localhost:8083
- Database Test: http://localhost:8083/db
- Health Check: http://localhost:8083/actuator/health

## Jenkins Pipeline

Complete the initial Jenkins and Nexus administrator setup.
Install the suggested Jenkins plugins.

Add Nexus username/password credentials in Jenkins with
the ID nexus-credentials.

Create a Pipeline job using Pipeline script from SCM.

Repository: https://github.com/Slodeh/devops-final-project.git
Branch: */main
Script Path: Jenkinsfile

The pipeline contains three stages:
1. Checkout Code
2. Build JAR
3. Upload to Nexus

The generated JAR is uploaded to the maven-snapshots repository.

## Configuration and Security

The MySQL ConfigMap contains demonstration credentials for
this local classroom project only. Production passwords should
be stored using Kubernetes Secrets.

Jenkins and Nexus administrator passwords are not included
in the source code.

## Verification

    kubectl get configmaps,deployments,pods,services,pvc -n devops-final
    kubectl get pv

All four deployments were successfully verified.
The Jenkins pipeline completed successfully, the JAR was
uploaded to Nexus, and the web application successfully
connected to MySQL.
