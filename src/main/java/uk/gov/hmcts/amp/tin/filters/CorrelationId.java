package uk.gov.hmcts.amp.tin.filters;

import java.util.regex.Pattern;

public final class CorrelationId {

    public static final String HEADER = "X-Correlation-Id";

    private static final Pattern VALID = Pattern.compile("[A-Za-z0-9._-]{32,64}");

    private CorrelationId() {
    }

    public static boolean isValid(final String candidate) {
        return candidate != null && VALID.matcher(candidate).matches();
    }
}
