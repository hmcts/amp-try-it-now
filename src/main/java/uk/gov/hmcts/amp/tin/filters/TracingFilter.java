package uk.gov.hmcts.amp.tin.filters;

import jakarta.annotation.Nonnull;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.slf4j.MDC;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.UUID;

// Runs before ApiAuthFilter so refusals carry the ID too.
@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public class TracingFilter extends OncePerRequestFilter {

    private static final String RESOLVED_ID = TracingFilter.class.getName() + ".resolvedId";

    @Override
    protected boolean shouldNotFilter(@Nonnull final HttpServletRequest request) {
        final String path = request.getRequestURI();
        return "/".equals(path)
                || path.startsWith("/health")
                || path.startsWith("/info")
                || path.startsWith("/prometheus");
    }

    @Override
    protected boolean shouldNotFilterErrorDispatch() {
        return false;
    }

    @Override
    protected void doFilterInternal(@Nonnull final HttpServletRequest request,
                                    @Nonnull final HttpServletResponse response,
                                    @Nonnull final FilterChain filterChain) throws ServletException, IOException {
        try {
            final String correlationId = getCorrelationId(request);
            request.setAttribute(RESOLVED_ID, correlationId);
            MDC.put(CorrelationId.HEADER, correlationId);
            response.setHeader(CorrelationId.HEADER, correlationId);
            filterChain.doFilter(request, response);
        } finally {
            MDC.remove(CorrelationId.HEADER);
        }
    }

    private String getCorrelationId(final HttpServletRequest request) {
        if (request.getAttribute(RESOLVED_ID) instanceof String resolved) {
            return resolved;
        }
        final String existingId = request.getHeader(CorrelationId.HEADER);
        return CorrelationId.isValid(existingId) ? existingId : UUID.randomUUID().toString();
    }
}
