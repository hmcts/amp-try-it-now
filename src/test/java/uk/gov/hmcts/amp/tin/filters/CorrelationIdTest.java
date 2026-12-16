package uk.gov.hmcts.amp.tin.filters;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class CorrelationIdTest {

    @ParameterizedTest
    @ValueSource(strings = {
        "abc.123_XYZ-7.abc.123_XYZ-7.abc1",
        "00000000000000000000000000000000",
        "a.b_c-d.a.b_c-d.a.b_c-d.a.b_c-d.a.b_c-d.a.b_c-d.a.b_c-d.a.b_c-"
    })
    void an_id_within_the_rule_should_be_valid(final String candidate) {
        assertThat(CorrelationId.isValid(candidate)).isTrue();
    }

    @Test
    void generated_uuid_should_be_valid() {
        assertThat(CorrelationId.isValid(UUID.randomUUID().toString())).isTrue();
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {
        "abc-123",
        "abc def abc def abc def abc def abc",
        "abc\ninfo: forged abc def abc def ab",
        "abc/123/abc/123/abc/123/abc/123/abc"
    })
    void an_id_breaking_the_rule_should_be_invalid(final String candidate) {
        assertThat(CorrelationId.isValid(candidate)).isFalse();
    }

    @Test
    void an_id_longer_than_the_maximum_should_be_invalid() {
        assertThat(CorrelationId.isValid("a".repeat(65))).isFalse();
    }

    @Test
    void an_id_at_each_boundary_should_be_valid() {
        assertThat(CorrelationId.isValid("a".repeat(32))).isTrue();
        assertThat(CorrelationId.isValid("a".repeat(64))).isTrue();
        assertThat(CorrelationId.isValid("a".repeat(31))).isFalse();
    }
}
