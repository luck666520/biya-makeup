package com.yb.core;

import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 极简 JSON 工具
 * <p>
 * 没有引 Jackson/Gson，自己实现三种能力：
 * 1. write(obj)：把对象、Map、集合、基本类型转成 JSON 字符串（Bean 走反射读字段）
 * 2. parse(text)：把 JSON 解析成 Map / List / String / Long / Double / Boolean
 * 3. toBean(map, Class)：把请求体 Map 填进实体对象，做类型转换
 * <p>
 * 够本项目用：出参全是实体或 R，入参全是实体或少量简单类型。
 */
public final class Json {

    private static final DateTimeFormatter DATE_TIME = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private Json() {
    }

    // ---------------- 序列化 ----------------

    public static String write(Object value) {
        StringBuilder sb = new StringBuilder(256);
        writeValue(sb, value);
        return sb.toString();
    }

    private static void writeValue(StringBuilder sb, Object v) {
        if (v == null) {
            sb.append("null");
        } else if (v instanceof String s) {
            writeString(sb, s);
        } else if (v instanceof Boolean b) {
            sb.append(b);
        } else if (v instanceof Number n) {
            sb.append(n.toString());
        } else if (v instanceof LocalDateTime t) {
            writeString(sb, t.format(DATE_TIME));
        } else if (v instanceof LocalDate d) {
            writeString(sb, d.toString());
        } else if (v instanceof Map<?, ?> map) {
            sb.append('{');
            boolean first = true;
            for (Map.Entry<?, ?> e : map.entrySet()) {
                if (!first) {
                    sb.append(',');
                }
                first = false;
                writeString(sb, String.valueOf(e.getKey()));
                sb.append(':');
                writeValue(sb, e.getValue());
            }
            sb.append('}');
        } else if (v instanceof Collection<?> list) {
            sb.append('[');
            boolean first = true;
            for (Object item : list) {
                if (!first) {
                    sb.append(',');
                }
                first = false;
                writeValue(sb, item);
            }
            sb.append(']');
        } else if (v.getClass().isArray()) {
            sb.append('[');
            int len = java.lang.reflect.Array.getLength(v);
            for (int i = 0; i < len; i++) {
                if (i > 0) {
                    sb.append(',');
                }
                writeValue(sb, java.lang.reflect.Array.get(v, i));
            }
            sb.append(']');
        } else {
            writeBean(sb, v);
        }
    }

    private static void writeBean(StringBuilder sb, Object bean) {
        sb.append('{');
        boolean first = true;
        for (Class<?> c = bean.getClass(); c != null && c != Object.class; c = c.getSuperclass()) {
            for (Field f : c.getDeclaredFields()) {
                int mod = f.getModifiers();
                if (Modifier.isStatic(mod) || Modifier.isTransient(mod) || f.isSynthetic()) {
                    continue;
                }
                // 密码哈希永远不出现在返回给前端的 JSON 里
                if ("password".equals(f.getName())) {
                    continue;
                }
                f.setAccessible(true);
                Object val;
                try {
                    val = f.get(bean);
                } catch (IllegalAccessException e) {
                    continue;
                }
                if (!first) {
                    sb.append(',');
                }
                first = false;
                writeString(sb, f.getName());
                sb.append(':');
                writeValue(sb, val);
            }
        }
        sb.append('}');
    }

    private static void writeString(StringBuilder sb, String s) {
        sb.append('"');
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '"' -> sb.append("\\\"");
                case '\\' -> sb.append("\\\\");
                case '\n' -> sb.append("\\n");
                case '\r' -> sb.append("\\r");
                case '\t' -> sb.append("\\t");
                case '\b' -> sb.append("\\b");
                case '\f' -> sb.append("\\f");
                default -> {
                    if (ch < 0x20) {
                        sb.append(String.format("\\u%04x", (int) ch));
                    } else {
                        sb.append(ch);
                    }
                }
            }
        }
        sb.append('"');
    }

    // ---------------- 解析 ----------------

    public static Object parse(String text) {
        if (text == null || text.isBlank()) {
            return null;
        }
        Parser p = new Parser(text);
        p.skipSpace();
        Object v = p.readValue();
        return v;
    }

    /** 解析请求体成 Map，空体返回空 Map */
    @SuppressWarnings("unchecked")
    public static Map<String, Object> parseObject(String text) {
        Object v = parse(text);
        if (v instanceof Map<?, ?> m) {
            return (Map<String, Object>) m;
        }
        return new LinkedHashMap<>();
    }

    /** 把 Map 填进实体，字段名按驼峰对应 */
    public static <T> T toBean(Map<String, Object> map, Class<T> type) {
        try {
            T obj = type.getDeclaredConstructor().newInstance();
            if (map == null) {
                return obj;
            }
            for (Class<?> c = type; c != null && c != Object.class; c = c.getSuperclass()) {
                for (Field f : c.getDeclaredFields()) {
                    if (Modifier.isStatic(f.getModifiers()) || f.isSynthetic()) {
                        continue;
                    }
                    if (!map.containsKey(f.getName())) {
                        continue;
                    }
                    Object raw = map.get(f.getName());
                    Object converted = convertTyped(raw, f.getType(), f.getGenericType());
                    if (converted == null && raw != null) {
                        continue;
                    }
                    f.setAccessible(true);
                    f.set(obj, converted);
                }
            }
            return obj;
        } catch (ReflectiveOperationException e) {
            throw new IllegalStateException("请求体转 " + type.getSimpleName() + " 失败：" + e.getMessage(), e);
        }
    }

    /**
     * 带泛型的转换：List&lt;Long&gt; 这种要把每个元素单独转，
     * 否则 JSON 里的 9 会被解析成 Integer，赋给 List&lt;Long&gt; 后一取值就炸。
     */
    private static Object convertTyped(Object raw, Class<?> target, java.lang.reflect.Type genericType) {
        if (raw == null) {
            return null;
        }
        if (java.util.Collection.class.isAssignableFrom(target) && raw instanceof List<?> list) {
            Class<?> elemType = Object.class;
            if (genericType instanceof java.lang.reflect.ParameterizedType pt
                    && pt.getActualTypeArguments().length == 1
                    && pt.getActualTypeArguments()[0] instanceof Class<?> clazz) {
                elemType = clazz;
            }
            List<Object> out = new ArrayList<>();
            for (Object item : list) {
                out.add(convert(item, elemType));
            }
            return out;
        }
        return convert(raw, target);
    }

    private static Object convert(Object raw, Class<?> target) {
        if (raw == null) {
            return null;
        }
        if (target.isInstance(raw)) {
            return raw;
        }
        String s = String.valueOf(raw).trim();
        if (s.isEmpty() || "null".equalsIgnoreCase(s)) {
            return null;
        }
        try {
            if (target == String.class) {
                return s;
            }
            if (target == Long.class || target == long.class) {
                return raw instanceof Number n ? n.longValue() : Long.parseLong(s);
            }
            if (target == Integer.class || target == int.class) {
                return raw instanceof Number n ? n.intValue() : Integer.parseInt(s);
            }
            if (target == Short.class || target == short.class) {
                return Short.parseShort(s);
            }
            if (target == Double.class || target == double.class) {
                return raw instanceof Number n ? n.doubleValue() : Double.parseDouble(s);
            }
            if (target == BigDecimal.class) {
                return new BigDecimal(s);
            }
            if (target == Boolean.class || target == boolean.class) {
                return "true".equalsIgnoreCase(s) || "1".equals(s);
            }
            if (target == LocalDateTime.class) {
                if (raw instanceof Number n) {
                    return LocalDateTime.ofInstant(java.time.Instant.ofEpochMilli(n.longValue()), java.time.ZoneId.systemDefault());
                }
                String t = s.replace('T', ' ');
                if (t.length() == 16) {
                    t = t + ":00";
                }
                return LocalDateTime.parse(t, DATE_TIME);
            }
            if (target == LocalDate.class) {
                return LocalDate.parse(s);
            }
        } catch (RuntimeException e) {
            throw new IllegalArgumentException("字段类型不对：" + s);
        }
        return null;
    }

    /** 递归下降解析器 */
    private static final class Parser {
        private final String src;
        private int pos;

        Parser(String src) {
            this.src = src;
        }

        void skipSpace() {
            while (pos < src.length() && Character.isWhitespace(src.charAt(pos))) {
                pos++;
            }
        }

        Object readValue() {
            skipSpace();
            if (pos >= src.length()) {
                return null;
            }
            char c = src.charAt(pos);
            return switch (c) {
                case '{' -> readObject();
                case '[' -> readArray();
                case '"' -> readString();
                case 't', 'f' -> readBoolean();
                case 'n' -> readNull();
                default -> readNumber();
            };
        }

        Map<String, Object> readObject() {
            Map<String, Object> map = new LinkedHashMap<>();
            pos++; // {
            skipSpace();
            if (pos < src.length() && src.charAt(pos) == '}') {
                pos++;
                return map;
            }
            while (pos < src.length()) {
                skipSpace();
                String key = readString();
                skipSpace();
                if (pos < src.length() && src.charAt(pos) == ':') {
                    pos++;
                }
                Object val = readValue();
                map.put(key, val);
                skipSpace();
                if (pos < src.length() && src.charAt(pos) == ',') {
                    pos++;
                    continue;
                }
                if (pos < src.length() && src.charAt(pos) == '}') {
                    pos++;
                }
                break;
            }
            return map;
        }

        List<Object> readArray() {
            List<Object> list = new ArrayList<>();
            pos++; // [
            skipSpace();
            if (pos < src.length() && src.charAt(pos) == ']') {
                pos++;
                return list;
            }
            while (pos < src.length()) {
                list.add(readValue());
                skipSpace();
                if (pos < src.length() && src.charAt(pos) == ',') {
                    pos++;
                    continue;
                }
                if (pos < src.length() && src.charAt(pos) == ']') {
                    pos++;
                }
                break;
            }
            return list;
        }

        String readString() {
            StringBuilder sb = new StringBuilder();
            pos++; // 开头的引号
            while (pos < src.length()) {
                char c = src.charAt(pos++);
                if (c == '"') {
                    break;
                }
                if (c == '\\' && pos < src.length()) {
                    char e = src.charAt(pos++);
                    switch (e) {
                        case 'n' -> sb.append('\n');
                        case 'r' -> sb.append('\r');
                        case 't' -> sb.append('\t');
                        case 'b' -> sb.append('\b');
                        case 'f' -> sb.append('\f');
                        case 'u' -> {
                            if (pos + 4 <= src.length()) {
                                sb.append((char) Integer.parseInt(src.substring(pos, pos + 4), 16));
                                pos += 4;
                            }
                        }
                        default -> sb.append(e);
                    }
                    continue;
                }
                sb.append(c);
            }
            return sb.toString();
        }

        Boolean readBoolean() {
            if (src.startsWith("true", pos)) {
                pos += 4;
                return Boolean.TRUE;
            }
            pos += 5;
            return Boolean.FALSE;
        }

        Object readNull() {
            pos += 4;
            return null;
        }

        Object readNumber() {
            int start = pos;
            while (pos < src.length()) {
                char c = src.charAt(pos);
                if (c == '-' || c == '+' || c == '.' || c == 'e' || c == 'E' || Character.isDigit(c)) {
                    pos++;
                } else {
                    break;
                }
            }
            String num = src.substring(start, pos);
            if (num.isEmpty()) {
                pos++;
                return null;
            }
            if (num.contains(".") || num.contains("e") || num.contains("E")) {
                return Double.parseDouble(num);
            }
            long l = Long.parseLong(num);
            return (l >= Integer.MIN_VALUE && l <= Integer.MAX_VALUE) ? (Object) (int) l : (Object) l;
        }
    }
}
