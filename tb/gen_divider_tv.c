#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <time.h>

// Mo phong bo chia 32-bit khong dau (unsigned divider)
// Neu b == 0: quy uoc q = 0xFFFFFFFF, r = a (tuy chinh theo thiet ke phan cung cua ban)
void simulate_divider_unsigned(uint32_t a, uint32_t b, uint32_t *q, uint32_t *r) {
    if (b == 0) {
        *q = 0xFFFFFFFFu;
        *r = a;
    } else {
        *q = a / b;
        *r = a % b;
    }
}

// Ghi 1 dong test vector vao file theo dinh dang: AAAAAAAA_BBBBBBBB_QQQQQQQQ_RRRRRRRR
void write_vector(FILE *fp, uint32_t a, uint32_t b) {
    uint32_t q = 0;
    uint32_t r = 0;

    simulate_divider_unsigned(a, b, &q, &r);

    fprintf(fp, "%08X_%08X_%08X_%08X\n", a, b, q, r);
}

int main() {
    FILE *fp = fopen("divider_tv.tv", "w");
    if (!fp) {
        printf("Loi tao file divider_tv.tv!\n");
        return 1;
    }

    // Cac gia tri goc (corner cases) quan trong cho bo chia 32-bit
    uint32_t test_values[] = {
        0x00000000u, 0x00000001u, 0x00000002u, 0x00000003u,
        0x00000005u, 0x0000000Au, 0x000000FFu, 0x0000FFFFu,
        0x7FFFFFFFu, 0x80000000u, 0xFFFFFFFEu, 0xFFFFFFFFu,
        0x55555555u, 0xAAAAAAAAu
    };
    int num_vals = sizeof(test_values) / sizeof(test_values[0]);

    // 1. Sinh toan bo cap (a, b) tu tap gia tri goc (bao gom ca b = 0)
    for (int i = 0; i < num_vals; i++) {
        for (int j = 0; j < num_vals; j++) {
            write_vector(fp, test_values[i], test_values[j]);
        }
    }

    // 2. Sinh them cac truong hop chia cho 0 voi so bi chia ngau nhien
    srand((unsigned int)time(NULL));
    for (int i = 0; i < 100; i++) {
        uint32_t a_zero_div = ((uint32_t)rand() << 16) | (rand() & 0xFFFFu);
        write_vector(fp, a_zero_div, 0x00000000u);
    }

    // 3. Sinh ngau nhien 2000 cap (a, b) 32-bit
    for (int i = 0; i < 2000; i++) {
        uint32_t a = ((uint32_t)rand() << 16) | (rand() & 0xFFFFu);
        uint32_t b = ((uint32_t)rand() << 16) | (rand() & 0xFFFFu);
        write_vector(fp, a, b);
    }

    fclose(fp);
    printf("Da tao thanh cong file divider_tv.tv!\n");
    return 0;
}
