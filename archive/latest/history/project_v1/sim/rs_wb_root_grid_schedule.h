// Four GF products and one reciprocal per issue edge. No variable work.
typedef struct {
    unsigned cycles, products, inverses, pending;
    unsigned u_banks;
    uint8_t derivative[K], reciprocal[K];
} rg_clock;

static unsigned rg_scheduled_cases;
static uint8_t rg_x2[N], rg_aw[K];

static void rg_u_access(rg_clock *s, unsigned j) {
    const unsigned bank = 1u << (j % 4);
    if (s->u_banks & bank) {
        fputs("root-grid U state bank overbooked\n", stderr); exit(3);
    }
    s->u_banks |= bank;
}

static void rg_step(rg_clock *s, unsigned products) {
    if (products > 4) { fputs("root-grid GF port overbooked\n", stderr); exit(3); }
    s->cycles++;
    s->products += products;
    s->u_banks = 0;
    for (unsigned j = 0; j < K; j++) if (s->pending & (1u << j)) {
        s->reciprocal[j] = inv(s->derivative[j] ? s->derivative[j] : 1);
        s->pending &= ~(1u << j);
        s->inverses++;
        break;
    }
}

static void rg_scheduled_check(const uint8_t received[N], const uint8_t expected[K], int expected_ok) {
    rg_clock s = {0};
    uint8_t ec[16], uc[7];
    uint8_t x_pair[2], square_pair[2], u_square[4], u_weight[4], u_aw[4];
    uint8_t value[K], depth[K] = {0}, roots[K] = {0}, h[K], result[K];
    unsigned root_count = 0;
    const int de = degree(direct_e);
    if (!rg_scheduled_cases) {
        for (int j = 0; j < N; j++) rg_x2[j] = mul(points[j], points[j]);
        for (int j = 0; j < K; j++) rg_aw[j] = mul(weights[N-K+j], eval(re_g, points[N-K+j]));
    }
    for (int j = 0; j < K; j++) {
        h[j] = eval(direct_h, points[N-K+j]); // Supplied by the anchor front end.
    }
    // One basis word per request, delivered one clock later. Retain E and odd U.
    for (int j = 0; j <= 16; j++) {
        if (j) {
            ec[j-1] = direct_e.c[j-1];
            if (!(j & 1) && j <= 14) uc[(j-2)/2] = direct_q.c[j-1];
        }
        rg_step(&s, 0);
    }
    for (int j = 0; j < K; j++) value[j] = uc[6];
    for (int lane = 0; lane < 2; lane++) {
        x_pair[lane] = points[lane];
        square_pair[lane] = rg_x2[lane];
    }
    for (int pair = 0; pair < N/2; pair++) {
        uint8_t even[2] = {ec[14], ec[14]};
        uint8_t odd[2] = {ec[15], ec[15]};
        const int u_pair = 2*(pair % (K/2));
        for (int i = 6; i >= 0; i--) {
            for (int lane = 0; lane < 2; lane++) {
                even[lane] = mul(even[lane], square_pair[lane]) ^ ec[2*i];
                odd[lane] = mul(odd[lane], square_pair[lane]) ^ ec[2*i+1];
                if (i == 0) u_square[lane] = rg_x2[N-K+u_pair+lane];
            }
            rg_step(&s, 4);
        }
        uint8_t e[2];
        for (int lane = 0; lane < 2; lane++) {
            int u = u_pair+lane;
            e[lane] = even[lane] ^ mul(x_pair[lane], odd[lane]);
            // The two unused product lanes advance a public U' pair.
            rg_u_access(&s, u);
            value[u] = mul(value[u], u_square[lane]) ^ uc[5-depth[u]];
            depth[u]++;
        }
        rg_step(&s, 4);
        for (int lane = 0; lane < 2; lane++) {
            int j = 2*pair+lane;
            if (j+2 < N) {
                x_pair[lane] = points[j+2];
                square_pair[lane] = rg_x2[j+2];
            }
            root_count += e[lane] == 0;
            if (j >= N-K) {
                int u = j-(N-K);
                roots[u] = e[lane] == 0;
                s.derivative[u] = odd[lane];
                s.pending |= 1u << u;
            }
        }
    }
    for (int lane = 0; lane < 4; lane++) u_square[lane] = rg_x2[N-K+lane];
    for (int base = 0; base < K; base += 4) {
        const int drain = base == K-4 ? 4 : 3;
        for (int edge = 0; edge < drain; edge++) {
            unsigned issued = 0, coefficient_reads = 0;
            for (int j = base; j < base+4; j++) if (depth[j] < 6) {
                rg_u_access(&s, j);
                coefficient_reads |= 1u << (5-depth[j]);
                value[j] = mul(value[j], u_square[j-base]) ^ uc[5-depth[j]];
                depth[j]++;
                issued++;
            }
            coefficient_reads &= coefficient_reads - 1;
            if (coefficient_reads & (coefficient_reads - 1)) {
                fputs("root-grid U coefficient ports overbooked\n", stderr); exit(3);
            }
            rg_step(&s, issued);
        }
        for (int lane = 0; lane < 4; lane++)
            if (base+4+lane < K) u_square[lane] = rg_x2[N-K+base+4+lane];
    }
    if (s.pending || s.inverses != K) { fputs("root-grid inverse deadline missed\n", stderr); exit(3); }
    int ok = de >= 0 && de <= 15 && degree(direct_q) < de && root_count == (unsigned)de;
    for (int base = 0; base < K; base += 4) {
        for (int j = base; j < base+4; j++) {
            rg_u_access(&s, j);
            value[j] = mul(value[j], s.reciprocal[j]);
            u_aw[j-base] = rg_aw[j];
            u_weight[j-base] = weights[N-K+j];
        }
        rg_step(&s, 4);
        for (int j = base; j < base+4; j++) {
            rg_u_access(&s, j);
            value[j] = mul(value[j], u_aw[j-base]);
        }
        rg_step(&s, 4);
        for (int j = base; j < base+4; j++) {
            const uint8_t corrected = mul(h[j], u_weight[j-base]) ^ value[j];
            result[j] = roots[j] ? corrected : received[N-K+j];
            if (roots[j] && !s.derivative[j]) ok = 0;
        }
        rg_step(&s, 4);
    }
    for (int j = 0; j < K; j++)
        if (depth[j] != 6) { fputs("root-grid incomplete U derivative\n", stderr); exit(3); }
    if (s.cycles != 226 || s.products != 834 || s.inverses != 16 || s.pending ||
        ok != expected_ok || (ok && memcmp(result, expected, K))) {
        fprintf(stderr, "root-grid schedule disagreement case=%u cycles=%u products=%u inverses=%u\n",
                rg_scheduled_cases, s.cycles, s.products, s.inverses);
        exit(3);
    }
    rg_scheduled_cases++;
}
