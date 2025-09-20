#!/bin/bash

echo "🐳 Docker Compose Demo"
echo "====================="
echo ""

# Check if Docker Compose is available
if ! command -v docker-compose &> /dev/null && ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed or not in PATH"
    exit 1
fi

# Check if Docker Compose is available
if command -v docker-compose &> /dev/null; then
    COMPOSE_CMD="docker-compose"
elif docker compose version &> /dev/null; then
    COMPOSE_CMD="docker compose"
else
    echo "❌ Docker Compose is not available"
    exit 1
fi

echo "✅ Docker Compose is available"
$COMPOSE_CMD --version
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

echo "🐳 Starting Docker Compose services..."
echo ""

# Start services
$COMPOSE_CMD up -d

if [ $? -eq 0 ]; then
    echo "✅ All services started successfully!"
    echo ""
    
    echo "🌐 Services available at:"
    echo "   JVM version:    http://localhost:8080"
    echo "   Native version: http://localhost:8081"
    echo "   Load balancer:  http://localhost:80"
    echo ""
    
    echo "📊 Test endpoints:"
    echo "   curl http://localhost:8080/people/John"
    echo "   curl http://localhost:8081/people/John"
    echo "   curl http://localhost:80/jvm/people/John"
    echo "   curl http://localhost:80/native/people/John"
    echo ""
    
    echo "📋 Container status:"
    $COMPOSE_CMD ps
    echo ""
    
    echo "🛑 To stop services:"
    echo "   $COMPOSE_CMD down"
    echo ""
    
    echo "📊 To view logs:"
    echo "   $COMPOSE_CMD logs -f"
    echo ""
    
    # Ask if user wants to view logs
    read -p "Would you like to view the logs? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "📋 Viewing logs (Press Ctrl+C to exit)..."
        $COMPOSE_CMD logs -f
    fi
else
    echo "❌ Failed to start services!"
    exit 1
fi
