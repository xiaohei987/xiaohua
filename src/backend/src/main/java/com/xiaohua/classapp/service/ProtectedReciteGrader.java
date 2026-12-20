package com.xiaohua.classapp.service;

import net.sourceforge.pinyin4j.PinyinHelper;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
public class ProtectedReciteGrader {
    private static final Pattern BLANK_PATTERN = Pattern.compile("\\{([^{}]*)}");
    private static final Pattern PUNCTUATION = Pattern.compile("[，。、！？：；“”‘’（）《》,.!?:;'\"()<>\\[\\]{}\\s]");

    public Scores grade(String content, boolean table, List<String> fillAnswers,
                        String transcript, List<String> dictationAnswers) {
        List<String> blanks = extractBlanks(content);
        List<String> lines = extractFullLines(content);
        double fill = scoreFill(blanks, fillAnswers == null ? List.of() : fillAnswers);
        if (table) {
            return new Scores(fill, 100, 100);
        }
        double recite = scoreRecite(transcript, lines);
        double dictation = scoreDictation(lines,
                dictationAnswers == null ? List.of() : dictationAnswers);
        return new Scores(fill, recite, dictation);
    }

    private double scoreFill(List<String> expected, List<String> actual) {
        int valid = 0;
        int correct = 0;
        for (int i = 0; i < expected.size(); i++) {
            String answer = normalize(expected.get(i));
            if (answer.isEmpty()) continue;
            valid++;
            String user = i < actual.size() ? normalize(actual.get(i)) : "";
            if (!user.isEmpty() && (user.equals(answer) || lcsRatio(user, answer) >= 0.8)) {
                correct++;
            }
        }
        return valid == 0 ? 100 : correct * 100.0 / valid;
    }

    private double scoreRecite(String transcript, List<String> expectedLines) {
        List<String> expected = toPinyinSequence(String.join("", expectedLines));
        List<String> actual = toPinyinSequence(transcript == null ? "" : transcript);
        if (expected.isEmpty()) return 0;
        return lcsLength(actual, expected) * 100.0 / expected.size();
    }

    private double scoreDictation(List<String> expectedLines, List<String> actualLines) {
        if (expectedLines.isEmpty()) return 0;
        int matched = 0;
        for (int i = 0; i < expectedLines.size(); i++) {
            String actual = i < actualLines.size() ? actualLines.get(i) : "";
            if (lcsRatio(normalize(actual), normalize(expectedLines.get(i))) >= 0.8) {
                matched++;
            }
        }
        return matched * 100.0 / expectedLines.size();
    }

    private List<String> extractBlanks(String content) {
        List<String> result = new ArrayList<>();
        Matcher matcher = BLANK_PATTERN.matcher(content == null ? "" : content);
        while (matcher.find()) result.add(matcher.group(1).trim());
        return result;
    }

    private List<String> extractFullLines(String content) {
        String source = content == null ? "" : content.replace('|', ' ');
        source = BLANK_PATTERN.matcher(source).replaceAll("$1");
        List<String> result = new ArrayList<>();
        for (String line : source.split("[\\r\\n]+")) {
            if (!line.trim().isEmpty()) result.add(line.trim());
        }
        return result;
    }

    static String normalize(String input) {
        if (input == null) return "";
        StringBuilder folded = new StringBuilder();
        input.codePoints().forEach(cp -> {
            if (cp >= 0xFF01 && cp <= 0xFF5E) folded.appendCodePoint(cp - 0xFEE0);
            else if (cp == 0x2014 || cp == 0x2015 || cp == 0x2212) folded.append('-');
            else if (cp == 0x2103) folded.append('C');
            else if (cp == 0x00B0 || cp == 0xFE12 || (cp >= 0x2460 && cp <= 0x2473)) {
                // 与 Flutter TextMatcher 一致：忽略度符号、竖排句号和圈号序号。
            } else folded.appendCodePoint(cp);
        });
        return PUNCTUATION.matcher(folded.toString()).replaceAll("").trim();
    }

    private List<String> toPinyinSequence(String input) {
        List<String> result = new ArrayList<>();
        for (char ch : normalize(input).toCharArray()) {
            String[] values = PinyinHelper.toHanyuPinyinStringArray(ch);
            if (values == null || values.length == 0) {
                result.add(String.valueOf(ch).toLowerCase());
            } else {
                result.add(values[0].replaceAll("[0-9]", "")
                        .replace('v', 'ü').toLowerCase());
            }
        }
        return result;
    }

    private double lcsRatio(String actual, String expected) {
        if (expected.isEmpty()) return 0;
        return lcsLength(actual.chars().mapToObj(c -> String.valueOf((char) c)).toList(),
                expected.chars().mapToObj(c -> String.valueOf((char) c)).toList())
                / (double) expected.length();
    }

    private int lcsLength(List<String> left, List<String> right) {
        int[] previous = new int[right.size() + 1];
        for (String l : left) {
            int[] current = new int[right.size() + 1];
            for (int j = 1; j <= right.size(); j++) {
                current[j] = l.equals(right.get(j - 1))
                        ? previous[j - 1] + 1
                        : Math.max(previous[j], current[j - 1]);
            }
            previous = current;
        }
        return previous[right.size()];
    }

    public record Scores(double fillAccuracy, double reciteAccuracy, double dictationAccuracy) {}
}
