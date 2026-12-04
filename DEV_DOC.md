### Checking for TLSv1.2/v1.3
```
openssl s_client -connect login.42.fr:443 -tls1_2
openssl s_client -connect login.42.fr:443 -tls1_3
```
