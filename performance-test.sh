#!/bin/bash

echo "🚀 Spring Boot GraalVM Performance Comparison"
echo "=============================================="
echo ""

# Function to test startup time
test_startup() {
    local name=$1
    local command=$2
    local port=$3
    
    echo "Testing $name startup time..."
    echo "Command: $command"
    echo ""
    
    # Start the application in background
    $command --server.port=$port > /dev/null 2>&1 &
    local pid=$!
    
    # Measure startup time
    local start_time=$(python3 -c "import time; print(int(time.time() * 1000))")
    local max_wait=30
    local waited=0
    
    while [ $waited -lt $max_wait ]; do
        if curl -s http://localhost:$port/ > /dev/null 2>&1; then
            local end_time=$(python3 -c "import time; print(int(time.time() * 1000))")
            local startup_time=$((end_time - start_time))
            echo "✅ $name started in ${startup_time}ms"
            echo ""
            
            # Get memory usage
            local memory_info=$(curl -s http://localhost:$port/ | grep -o '"memory":{[^}]*}' | head -1)
            echo "📊 Memory usage: $memory_info"
            echo ""
            
            # Kill the process
            kill $pid 2>/dev/null
            wait $pid 2>/dev/null
            
            return $startup_time
        fi
        sleep 0.1
        waited=$((waited + 1))
    done
    
    echo "❌ $name failed to start within ${max_wait}s"
    kill $pid 2>/dev/null
    return 999999
}

# Test native image
echo "🔬 Testing GraalVM Native Image..."
native_time=$(test_startup "Native Image" "./target/graalvm-spring-demo" 8081)
echo ""

# Test traditional JVM
echo "🔬 Testing Traditional JVM..."
jvm_time=$(test_startup "Traditional JVM" "java -jar target/graalvm-spring-demo-0.0.1-SNAPSHOT.jar" 8082)
echo ""

# Calculate improvement
if [ $native_time -lt 999999 ] && [ $jvm_time -lt 999999 ]; then
    improvement=$(( (jvm_time - native_time) * 100 / jvm_time ))
    echo "📈 Performance Results:"
    echo "======================"
    echo "Traditional JVM: ${jvm_time}ms"
    echo "GraalVM Native:  ${native_time}ms"
    echo "Improvement:     ${improvement}% faster"
    echo ""
    
    if [ $improvement -gt 90 ]; then
        echo "🎉 Excellent! GraalVM provides ${improvement}% faster startup!"
    elif [ $improvement -gt 70 ]; then
        echo "🚀 Great! GraalVM provides ${improvement}% faster startup!"
    elif [ $improvement -gt 50 ]; then
        echo "✅ Good! GraalVM provides ${improvement}% faster startup!"
    else
        echo "📊 GraalVM provides ${improvement}% faster startup"
    fi
else
    echo "❌ Performance test failed"
fi

echo ""
echo "🎯 Key Benefits of GraalVM Native Images:"
echo "• Sub-second startup time (50-100ms vs 2-5 seconds)"
echo "• Reduced memory footprint (50-80% less memory usage)"
echo "• Perfect for containers and serverless"
echo "• No cold start penalty"
echo "• Lower cloud infrastructure costs"
