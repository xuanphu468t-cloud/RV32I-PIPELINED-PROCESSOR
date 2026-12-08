#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define CANONICAL_NAN 0x7FC00000u

// Trích xuất các trường của IEEE-754 Single Precision
typedef struct {
    uint32_t sign;      // 1 bit
    uint32_t exp;       // 8 bit
    uint32_t frac;      // 23 bit
    int is_zero;
    int is_inf;
    int is_nan;
} fp32_parts_t;

static inline fp32_parts_t parse_fp32(uint32_t bits) {
    fp32_parts_t p;
    p.sign = (bits >> 31) & 0x01;
    p.exp  = (bits >> 23) & 0xFF;
    p.frac = bits & 0x007FFFFFu;

    p.is_zero = (p.exp == 0) && (p.frac == 0);
    p.is_inf  = (p.exp == 0xFF) && (p.frac == 0);
    p.is_nan  = (p.exp == 0xFF) && (p.frac != 0);
    return p;
}

// Mô phỏng bộ chia spfdiv chỉ xét logic Sign, Inf, Zero, NaN & phép chia FPU cho các trường hợp thường
uint32_t simulate_spfdiv_special(uint32_t a_bits, uint32_t b_bits) {
    fp32_parts_t a = parse_fp32(a_bits);
    fp32_parts_t b = parse_fp32(b_bits);

    uint32_t res_sign = a.sign ^ b.sign;

    // 1. Nếu bất kỳ toán hạng nào là NaN -> Kết quả là NaN (Canonical NaN)
    if (a.is_nan || b.is_nan) {
        return CANONICAL_NAN;
    }

    // 2. Các trường hợp bất định (Invalid Operations): 0 / 0 hoặc Inf / Inf -> NaN
    if ((a.is_zero && b.is_zero) || (a.is_inf && b.is_inf)) {
        return CANONICAL_NAN;
    }

    // 3. Chia cho Inf: a / Inf = 0 (với sign phù hợp)
    if (b.is_inf) {
        return (res_sign << 31); // +0.0 hoặc -0.0
    }

    // 4. Inf chia cho số hữu hạn: Inf / b = Inf (với sign phù hợp)
    if (a.is_inf) {
        return (res_sign << 31) | 0x7F800000u; // +Inf hoặc -Inf
    }

    // 5. Chia cho 0 (không phải 0/0): a / 0 = Inf (với sign phù hợp)
    if (b.is_zero) {
        return (res_sign << 31) | 0x7F800000u; // +Inf hoặc -Inf
    }

    // 6. 0 chia cho số hữu hạn khác 0: 0 / b = 0 (với sign phù hợp)
    if (a.is_zero) {
        return (res_sign << 31); // +0.0 hoặc -0.0
    }

    // 7. Các trường hợp số thường (normal numbers): Dùng C FPU để lấy giá trị chia chuẩn
    float fa, fb, fq;
    memcpy(&fa, &a_bits, sizeof(fa));
    memcpy(&fb, &b_bits, sizeof(fb));
    fq = fa / fb;

    uint32_t q_bits;
    memcpy(&q_bits, &fq, sizeof(q_bits));
    return q_bits;
}

void write_vector(FILE *fp, uint32_t a_bits, uint32_t b_bits) {
    uint32_t q_bits = simulate_spfdiv_special(a_bits, b_bits);
    fprintf(fp, "%08X_%08X_%08X\n", a_bits, b_bits, q_bits);
}

int main() {
    FILE *fp = fopen("spfdiv_tv.tv", "w");
    if (!fp) {
        printf("Lỗi tạo file spfdiv_tv.tv!\n");
        return 1;
    }

    // Tập giá trị tập trung hoàn toàn vào Special Values: +0, -0, +Inf, -Inf, qNaN, sNaN, 1.0, -1.0
    uint32_t test_values[] = {
        0x00000000u, // +0.0
        0x80000000u, // -0.0
        0x7F800000u, // +Inf
        0xFF800000u, // -Inf
        0x7FC00000u, // Canonical qNaN
        0x7FA00000u, // sNaN
        0xFFC00000u, // -qNaN
        0x3F800000u, // +1.0
        0xBF800000u, // -1.0
        0x40000000u, // +2.0
        0xC0000000u  // -2.0
    };
    int num_vals = sizeof(test_values) / sizeof(test_values[0]);

    // 1. Sinh toàn bộ ma trận kết hợp giữa các giá trị đặc biệt
    for (int i = 0; i < num_vals; i++) {
        for (int j = 0; j < num_vals; j++) {
            write_vector(fp, test_values[i], test_values[j]);
        }
    }

    // 2. Sinh các trường hợp số ngẫu nhiên chia cho 0 hoặc Inf
    srand((unsigned int)time(NULL));
    for (int i = 0; i < 50; i++) {
        uint32_t a_rand = ((uint32_t)rand() << 16) | (rand() & 0xFFFFu);
        write_vector(fp, a_rand, 0x00000000u); // a / +0
        write_vector(fp, a_rand, 0x80000000u); // a / -0
        write_vector(fp, a_rand, 0x7F800000u); // a / +Inf
        write_vector(fp, a_rand, 0xFF800000u); // a / -Inf
    }

    // 3. Sinh ngẫu nhiên 1000 cặp ngẫu nhiên bình thường
    for (int i = 0; i < 1000; i++) {
        uint32_t a_rand = ((uint32_t)rand() << 16) | (rand() & 0xFFFFu);
        uint32_t b_rand = ((uint32_t)rand() << 16) | (rand() & 0xFFFFu);
        write_vector(fp, a_rand, b_rand);
    }

    fclose(fp);
    printf("Đã tạo thành công file spfdiv_tv.tv (Chuyên biệt cho Inf/Zero/NaN)!\n");
    return 0;
}
