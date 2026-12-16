package uk.gov.hmcts.amp.tin.filters;

import jakarta.servlet.FilterChain;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.MethodSource;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;
import org.slf4j.MDC;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.web.util.WebUtils;

import java.util.concurrent.atomic.AtomicReference;
import java.util.stream.Stream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static uk.gov.hmcts.amp.tin.filters.CorrelationId.HEADER;

class TracingFilterTest {

    private static final String UUID_PATTERN =
            "[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}";

    private static final String VALID_ID = "abc.123_XYZ-7.abc.123_XYZ-7.abc1";

    private TracingFilter filter;
    private MockHttpServletResponse response;
    private AtomicReference<String> seenInMdc;
    private FilterChain chain;

    @BeforeEach
    void setUp() {
        filter = new TracingFilter();
        response = new MockHttpServletResponse();
        seenInMdc = new AtomicReference<>();
        chain = (req, res) -> seenInMdc.set(MDC.get(HEADER));
    }

    @Test
    @DisplayName("a valid inbound ID is reused, logged and echoed")
    void reusesInboundId() throws Exception {
        filter.doFilter(get("/slc/case/ABC/courtschedule", VALID_ID), response, chain);

        assertThat(seenInMdc.get()).isEqualTo(VALID_ID);
        assertThat(response.getHeader(HEADER)).isEqualTo(VALID_ID);
        assertThat(MDC.get(HEADER)).isNull();
    }

    @ParameterizedTest
    @ValueSource(strings = {"x-correlation-id", "X-CORRELATION-ID"})
    @DisplayName("the header name is matched case-insensitively")
    void matchesHeaderNameInAnyCase(final String headerName) throws Exception {
        final MockHttpServletRequest request = new MockHttpServletRequest("GET", "/slc/scenarios");
        request.addHeader(headerName, VALID_ID);

        filter.doFilter(request, response, chain);

        assertThat(response.getHeader(HEADER)).isEqualTo(VALID_ID);
    }

    @ParameterizedTest
    @NullAndEmptySource
    @MethodSource("unsafeIds")
    @DisplayName("a missing or unsafe inbound ID is replaced with a generated one")
    void generatesIdWhenMissingOrUnsafe(final String inbound) throws Exception {
        filter.doFilter(get("/rcc/courthouses/1", inbound), response, chain);

        assertThat(response.getHeader(HEADER)).matches(UUID_PATTERN);
        assertThat(seenInMdc.get()).isEqualTo(response.getHeader(HEADER));
    }

    @ParameterizedTest
    @ValueSource(strings = {"/", "/health", "/health/readiness", "/info", "/prometheus"})
    @DisplayName("platform endpoints are not traced")
    void skipsPlatformEndpoints(final String uri) throws Exception {
        filter.doFilter(get(uri, null), response, chain);

        assertThat(response.getHeader(HEADER)).isNull();
    }

    @Test
    @DisplayName("the ID is cleared even when the request fails")
    void clearsMdcOnFailure() {
        final FilterChain failing = (req, res) -> {
            throw new IllegalStateException("boom");
        };

        assertThatThrownBy(() -> filter.doFilter(get("/dl/documents", VALID_ID), response, failing))
                .isInstanceOf(IllegalStateException.class);
        assertThat(MDC.get(HEADER)).isNull();
    }

    @Test
    @DisplayName("an ID shorter than the rule allows is replaced")
    void an_id_below_the_minimum_length_should_be_replaced() throws Exception {
        filter.doFilter(get("/dl/documents", "abc-123"), response, chain);

        assertThat(response.getHeader(HEADER)).matches(UUID_PATTERN);
    }

    @Test
    @DisplayName("an error dispatch still carries a correlation ID")
    void an_error_dispatch_should_still_carry_an_id() throws Exception {
        final MockHttpServletRequest request = get("/slc/case/ABC/courtschedule", VALID_ID);
        request.setAttribute(WebUtils.ERROR_REQUEST_URI_ATTRIBUTE, "/slc/case/ABC/courtschedule");

        filter.doFilter(request, response, chain);

        assertThat(response.getHeader(HEADER)).isEqualTo(VALID_ID);
    }

    @Test
    @DisplayName("an error dispatch reuses the ID the first dispatch generated")
    void an_error_dispatch_should_reuse_the_generated_id() throws Exception {
        final MockHttpServletRequest request = get("/slc/case/ABC/courtschedule", null);

        filter.doFilter(request, response, chain);
        final String firstDispatchId = response.getHeader(HEADER);

        final MockHttpServletResponse errorResponse = new MockHttpServletResponse();
        request.setAttribute(WebUtils.ERROR_REQUEST_URI_ATTRIBUTE, "/slc/case/ABC/courtschedule");
        filter.doFilter(request, errorResponse, chain);

        assertThat(firstDispatchId).matches(UUID_PATTERN);
        assertThat(errorResponse.getHeader(HEADER)).isEqualTo(firstDispatchId);
    }

    static Stream<String> unsafeIds() {
        return Stream.of("abc\ninfo: forged", "abc def", "a".repeat(65));
    }

    private static MockHttpServletRequest get(final String uri, final String correlationId) {
        final MockHttpServletRequest request = new MockHttpServletRequest("GET", uri);
        if (correlationId != null) {
            request.addHeader(HEADER, correlationId);
        }
        return request;
    }
}
