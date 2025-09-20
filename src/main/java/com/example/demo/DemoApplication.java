package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDateTime;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

@SpringBootApplication
@RestController
public class DemoApplication {

    @Autowired
    private PersonRepository personRepository;

    public static void main(String[] args) {
        long startTime = System.currentTimeMillis();
        SpringApplication.run(DemoApplication.class, args);
        long endTime = System.currentTimeMillis();
        System.out.println("🚀 Application started in " + (endTime - startTime) + "ms");
    }

    @GetMapping("/")
    public Map<String, Object> home() {
        Map<String, Object> response = new HashMap<>();
        response.put("message", "Hello from GraalVM + Spring Boot!");
        response.put("timestamp", LocalDateTime.now());
        response.put("runtime", System.getProperty("java.runtime.name"));
        response.put("version", System.getProperty("java.version"));
        
        // Memory info
        Runtime runtime = Runtime.getRuntime();
        long totalMemory = runtime.totalMemory() / 1024 / 1024;
        long freeMemory = runtime.freeMemory() / 1024 / 1024;
        long usedMemory = totalMemory - freeMemory;
        
        Map<String, Object> memoryInfo = new HashMap<>();
        memoryInfo.put("total_mb", totalMemory);
        memoryInfo.put("used_mb", usedMemory);
        memoryInfo.put("free_mb", freeMemory);
        
        response.put("memory", memoryInfo);
        return response;
    }

    @GetMapping("/people")
    public List<Person> getAllPeople() {
        return personRepository.findAll();
    }

    @GetMapping("/people/{name}")
    public Person createPerson(@PathVariable String name) {
        Person person = new Person();
        person.setName(name);
        person.setCreatedAt(LocalDateTime.now());
        return personRepository.save(person);
    }

    @GetMapping("/performance")
    public Map<String, Object> performanceTest() {
        long startTime = System.nanoTime();
        
        // CPU-intensive task
        long sum = 0;
        for (int i = 0; i < 10000000; i++) {
            sum += Math.sqrt(i);
        }
        
        long endTime = System.nanoTime();
        long duration = (endTime - startTime) / 1000000; // Convert to milliseconds
        
        Map<String, Object> result = new HashMap<>();
        result.put("computation_time_ms", duration);
        result.put("result", sum);
        result.put("message", "Performance test completed");
        
        return result;
    }
}
