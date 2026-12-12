package com.devops.helloworld;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.jdbc.core.JdbcTemplate;

@RestController
public class HelloController {

    private final JdbcTemplate jdbcTemplate;

    public HelloController(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @GetMapping("/")
    public String hello() {
        return "Hello World! DevOps Final Project";
    }

    @GetMapping("/db")
    public String database() {
        jdbcTemplate.queryForObject("SELECT 1", Integer.class);
        return "Database connection successful!";
    }
}
