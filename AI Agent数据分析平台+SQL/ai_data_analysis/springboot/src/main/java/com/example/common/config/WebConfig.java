package com.example.common.config;

import jakarta.annotation.Resource;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Resource
    private JWTInterceptor jwtInterceptor;
    @Resource
    private AdminInterceptor adminInterceptor;

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(jwtInterceptor).addPathPatterns("/**")
                .excludePathPatterns("/")
                .excludePathPatterns(
                        "/user/login",
                        "/user/register",
                        "/files/download/**"
                );
        registry.addInterceptor(adminInterceptor)
                .addPathPatterns(
                        "/user/add", "/user/delete/**", "/user/selectPage",
                        "/dataset/add", "/dataset/update", "/dataset/delete/**", "/dataset/selectPage",
                        "/datasetTable/**", "/datasetField/**", "/metricDefinition/**",
                        "/aiModelConfig/add", "/aiModelConfig/update", "/aiModelConfig/delete/**", "/aiModelConfig/selectPage",
                        "/promptTemplate/**"
                );
    }

}
