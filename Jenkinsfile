pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
    }

    stages {
        stage('Checkout Code') {
            steps {
                checkout scm
            }
        }

        stage('Build JAR') {
            steps {
                sh 'sh ./mvnw -B -U -e clean package'
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }

        stage('Upload to Nexus') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'nexus-credentials',
                    usernameVariable: 'NEXUS_USER',
                    passwordVariable: 'NEXUS_PASS'
                )]) {
                    sh '''
set +x
SETTINGS=$(mktemp)
trap 'rm -f "$SETTINGS"' EXIT

cat > "$SETTINGS" <<'EOF'
<settings>
    <servers>
        <server>
            <id>nexus</id>
            <username>${env.NEXUS_USER}</username>
            <password>${env.NEXUS_PASS}</password>
        </server>
    </servers>
</settings>
EOF

sh ./mvnw -B -s "$SETTINGS" org.apache.maven.plugins:maven-deploy-plugin:3.1.3:deploy-file -Dfile=target/hello-world-0.0.1-SNAPSHOT.jar -DpomFile=pom.xml -DrepositoryId=nexus -Durl=http://nexus:8081/repository/maven-snapshots/
                    '''
                }
            }
        }
    }
}

