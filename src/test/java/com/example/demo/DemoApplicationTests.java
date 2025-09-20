package com.example.demo;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@ActiveProfiles("test")
class DemoApplicationTests {

    @Test
    void contextLoads() {
        // This test verifies that the Spring context loads successfully
        // without requiring web components that might not be available in native images
    }

}
