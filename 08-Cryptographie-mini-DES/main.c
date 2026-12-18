#include <stdio.h>
#include <stdlib.h>

#include <stdio.h>
#include <string.h>


int IP[8] = {2,6,3,1,4,8,5,7};
int FP[8] = {4,1,3,5,7,2,8,6};
int E[8]  = {4,1,2,3,2,3,4,1};
int P[4]  = {2,4,3,1};

int SBOX[4][4] = {
    {1,0,3,2},
    {3,2,1,0},
    {0,2,1,3},
    {3,1,0,2}
};

void printBinary(int val, int bits)
{
    for(int i = bits-1; i >=0; i--)
    {
        printf("%d", (val >> i) & 1);
    }
}

int permute8(int value, int table[])
{
    int result = 0;

    for(int i=0;i<8;i++)
    {
        int bit = (value >> (8 - table[i])) & 1;
        result |= bit << (7 - i);
    }

    return result;
}

int permute4(int value, int table[])
{
    int result = 0;

    for(int i=0;i<4;i++)
    {
        int bit = (value >> (4 - table[i])) & 1;
        result |= bit << (3 - i);
    }

    return result;
}

int expansion(int r)
{
    int result = 0;

    for(int i=0;i<8;i++)
    {
        int bit = (r >> (4 - E[i])) & 1;
        result |= bit << (7 - i);
    }

    return result;
}

int sboxLookup(int val)
{
    int b1 = (val >> 3) & 1;
    int b2 = (val >> 2) & 1;
    int b3 = (val >> 1) & 1;
    int b4 = val & 1;

    int row = (b1 << 1) | b4;
    int col = (b2 << 1) | b3;

    return SBOX[row][col];
}

int F(int R, int K)
{
    int expanded = expansion(R);

    printf("Expansion : ");
    printBinary(expanded,8);
    printf("\n");

    int x = expanded ^ K;

    printf("XOR clé   : ");
    printBinary(x,8);
    printf("\n");

    int left = (x >> 4) & 0xF;
    int right = x & 0xF;

    int s1 = sboxLookup(left);
    int s2 = sboxLookup(right);

    int combined = (s1 << 2) | s2;

    printf("SBOX      : ");
    printBinary(combined,4);
    printf("\n");

    int p = permute4(combined, P);

    printf("Permutation P : ");
    printBinary(p,4);
    printf("\n");

    return p;
}

int mini_des_encrypt(int plaintext, int key)
{
    printf("\n=== CHIFFREMENT ===\n");

    int ip = permute8(plaintext, IP);

    printf("Après IP : ");
    printBinary(ip,8);
    printf("\n");

    int L = (ip >> 4) & 0xF;
    int R = ip & 0xF;

    printf("L0 = ");
    printBinary(L,4);

    printf("  R0 = ");
    printBinary(R,4);
    printf("\n");

    int K1 = key;
    int K2 = ((key << 1) | (key >> 7)) & 0xFF;

    printf("\nK1 = ");
    printBinary(K1,8);

    printf("\nK2 = ");
    printBinary(K2,8);
    printf("\n");

    // TOUR 1
    printf("\n--- TOUR 1 ---\n");

    int f1 = F(R, K1);

    int newR = L ^ f1;
    L = R;
    R = newR;

    printf("Après Tour1 : ");
    printBinary(L,4);
    printf(" ");
    printBinary(R,4);
    printf("\n");

    // TOUR 2
    printf("\n--- TOUR 2 ---\n");

    int f2 = F(R, K2);

    newR = L ^ f2;
    L = R;
    R = newR;

    printf("Après Tour2 : ");
    printBinary(L,4);
    printf(" ");
    printBinary(R,4);
    printf("\n");

    int preoutput = (L << 4) | R;

    int cipher = permute8(preoutput, FP);

    printf("\nCipher Final : ");
    printBinary(cipher,8);

    printf(" = %d\n", cipher);

    return cipher;
}

int mini_des_decrypt(int ciphertext, int key)
{
    int ip = permute8(ciphertext, IP);

    int L = (ip >> 4) & 0xF;
    int R = ip & 0xF;

    int K1 = key;
    int K2 = ((key << 1) | (key >> 7)) & 0xFF;

    int f1 = F(R, K2);

    int newR = L ^ f1;
    L = R;
    R = newR;

    int f2 = F(R, K1);

    newR = L ^ f2;
    L = R;
    R = newR;

    int preoutput = (L << 4) | R;

    int plain = permute8(preoutput, FP);

    return plain;
}

int main()
{
    int plaintext = 12;
    int key = 10;

    printf("Plaintext : %d\n", plaintext);
    printf("Key       : %d\n", key);

    printf("\nPlaintext binaire : ");
    printBinary(plaintext,8);

    printf("\nKey binaire       : ");
    printBinary(key,8);
    printf("\n");

    int cipher = mini_des_encrypt(plaintext, key);

    printf("\n\n=== DECHIFFREMENT ===\n");

    int decrypted = mini_des_decrypt(cipher, key);

    printf("\nMessage dechiffre : ");
    printBinary(decrypted,8);

    printf(" = %d\n", decrypted);

    return 0;
}
