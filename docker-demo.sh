#!/bin/bash

echo "🐳 Spring Boot GraalVM Docker Demo"
echo "=================================="
echo ""

# Check if Docker is available
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed or not in PATH"
    exit 1
fi

echo "✅ Docker is available"
docker --version
echo ""

# Check if the application is built
if [ ! -f "target/graalvm-spring-demo-0.0.1-SNAPSHOT.jar" ]; then
    echo "🏗️  Building JVM application first..."
    ./mvnw clean package -q
    if [ $? -ne 0 ]; then
        echo "❌ JVM build failed!"
        exit 1
    fi
fi

# Check if native image is built
if [ ! -f "target/graalvm-spring-demo" ]; then
    echo "🏗️  Building native image first..."
    ./mvnw -Pnative -DskipTests native:compile
    if [ $? -ne 0 ]; then
        echo "❌ Native build failed!"
        exit 1
    fi
fi

echo "🐳 Building Docker images..."
echo ""

# Build traditional JVM Docker image
echo "📦 Building traditional JVM Docker image..."
docker build -f Dockerfile.jvm -t spring-demo:jvm .
if [ $? -eq 0 ]; then
    echo "✅ JVM Docker image built successfully"
else
    echo "❌ JVM Docker image build failed"
    exit 1
fi

# Build native Docker image
echo "📦 Building native Docker image..."
docker build -f Dockerfile.native -t spring-demo:native .
if [ $? -eq 0 ]; then
    echo "✅ Native Docker image built successfully"
else
    echo "❌ Native Docker image build failed"
    exit 1
fi

echo ""
echo "📊 Docker Image Comparison:"
echo "=========================="
docker images | grep spring-demo
echo ""

echo "🎯 Available Docker Commands:"
echo "1. Run traditional JVM container:"
echo "   docker run -p 8080:8080 spring-demo:jvm"
echo ""
echo "2. Run native container:"
echo "   docker run -p 8081:8080 spring-demo:native"
echo ""
echo "3. Compare startup times:"
echo "   time docker run --rm -p 8080:8080 spring-demo:jvm"
echo "   time docker run --rm -p 8081:8080 spring-demo:native"
echo ""
echo "4. Check container resource usage:"
echo "   docker stats"
echo ""

# Ask if user wants to run containers
read -p "Would you like to run both containers for comparison? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🚀 Starting containers..."
    echo ""
    
    # Start JVM container in background
    echo "Starting JVM container on port 8080..."
    docker run -d --name spring-demo-jvm -p 8080:8080 spring-demo:jvm
    
    # Start native container in background
    echo "Starting native container on port 8081..."
    docker run -d --name spring-demo-native -p 8081:8080 spring-demo:native
    
    echo ""
    echo "✅ Both containers are running!"
    echo "🌐 JVM version: http://localhost:8080"
    echo "🌐 Native version: http://localhost:8081"
    echo ""
    echo "📊 Test endpoints:"
    echo "   curl http://localhost:8080/people/John"
    echo "   curl http://localhost:8081/people/John"
    echo ""
    echo "🛑 To stop containers:"
    echo "   docker stop spring-demo-jvm spring-demo-native"
    echo "   docker rm spring-demo-jvm spring-demo-native"
    echo ""
    
    # Show container status
    echo "📋 Container Status:"
    docker ps | grep spring-demo
fi
