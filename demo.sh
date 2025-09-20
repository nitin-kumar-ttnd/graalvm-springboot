#!/bin/bash

echo "🚀 Spring Boot GraalVM Demo"
echo "=========================="
echo ""

# Check if Java is available
if ! command -v java &> /dev/null; then
    echo "❌ Java is not installed or not in PATH"
    exit 1
fi

# Check Java version
echo "📋 Java Version:"
java -version
echo ""

# Check if GraalVM is available
if command -v native-image &> /dev/null; then
    echo "✅ GraalVM Native Image is available"
    native-image --version
    echo ""
else
    echo "⚠️  GraalVM Native Image not found. You can still run the JVM version."
    echo ""
fi

echo "🏗️  Building the application..."
./mvnw clean package -q

if [ $? -eq 0 ]; then
    echo "✅ Build successful!"
    echo ""
    
    echo "🎯 Available commands:"
    echo "1. Run with traditional JVM:"
    echo "   java -jar target/graalvm-spring-demo-0.0.1-SNAPSHOT.jar"
    echo ""
    echo "2. Build native image (requires GraalVM):"
    echo "   ./mvnw -Pnative -DskipTests native:compile"
    echo ""
    echo "3. Run native executable (after building):"
    echo "   ./target/graalvm-spring-demo"
    echo ""
    echo "4. Test endpoints:"
    echo "   curl http://localhost:8080/"
    echo "   curl http://localhost:8080/people/John"
    echo "   curl http://localhost:8080/people"
    echo "   curl http://localhost:8080/performance"
    echo ""
    echo "📊 Performance comparison:"
    echo "   Traditional JVM: 2-5 seconds startup, 100-200MB memory"
    echo "   GraalVM Native:  50-100ms startup, 20-50MB memory"
    echo ""
    echo "🌐 Application will be available at: http://localhost:8080"
    echo "📊 H2 Console: http://localhost:8080/h2-console"
    echo "🔍 Actuator: http://localhost:8080/actuator/health"
    echo ""
    echo "📋 Additional Scripts:"
    echo "   ./demo-comparison.sh  - Show performance comparison"
    echo "   ./performance-test.sh - Run automated performance tests"
    echo "   ./docker-demo.sh      - Docker integration demo"
    echo "   ./docker-comparison.sh - Docker performance comparison"
    echo "   ./docker-compose-demo.sh - Docker Compose multi-container demo"
    echo ""
    
    # Ask if user wants to run the application
    read -p "Would you like to run the application now? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "🚀 Starting Spring Boot application..."
        echo "Press Ctrl+C to stop the application"
        echo ""
        java -jar target/graalvm-spring-demo-0.0.1-SNAPSHOT.jar
    fi
else
    echo "❌ Build failed!"
    exit 1
fi
