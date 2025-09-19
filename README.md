# 組合語言實作 Autokey_Cipher
## 運行流程
1. 讀取plaintext
2. 去除plaintext中的空格或標點符號
3. 利用random產生亂數作為加密的key
4. 透過產生的key，可以對plaintext加密，同時也能透過同樣的key對ciphertext解密
