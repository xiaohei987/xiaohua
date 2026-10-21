package com.xiaohua.classapp.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class MathVideoImagePolicyTest {

    @Test
    void acceptsAllConfiguredGradeRanges() {
        assertTrue(MathVideoImagePolicy.supports("mv004"));
        assertTrue(MathVideoImagePolicy.supports("mv057"));
        assertTrue(MathVideoImagePolicy.supports("mv117"));
        assertTrue(MathVideoImagePolicy.supports("mv8_003"));
        assertTrue(MathVideoImagePolicy.supports("mv8_165"));
        assertTrue(MathVideoImagePolicy.supports("mv9_023"));
        assertTrue(MathVideoImagePolicy.supports("mv9_131"));
    }

    @Test
    void rejectsAlgebraAndExcludedRanges() {
        assertFalse(MathVideoImagePolicy.supports("mv001"));
        assertFalse(MathVideoImagePolicy.supports("mv071"));
        assertFalse(MathVideoImagePolicy.supports("mv8_004"));
        assertFalse(MathVideoImagePolicy.supports("mv8_166"));
        assertFalse(MathVideoImagePolicy.supports("mv9_079"));
        assertFalse(MathVideoImagePolicy.supports("unknown"));
    }
}
