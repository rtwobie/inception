*This project has been created as part of the 42 curriculum by rha-le.*

# Inception

## Description
The goal of this project is to set up a small infrastructure composed of
different services under specific constraints using **Docker**. This project is
designed to teach the student about **Docker** and **Docker compose**.

### [Containers vs. virtual machines](https://docs.docker.com/learn/content/what-is-a-container/?path=get-started-with-docker-containers#containers-versus-virtual-machines)
VMs simulate a whole computer which means they not only have to run the service
with all the libraries and dependancies but also have to boot with a kernel and
operating system. Containers on the other hand, because they are only processes,
run directly on the host. This makes containers smaller and start faster

### What is SSL/TLS?
### How HTTP and TLS work together
While HTTP sends data in plain text, HTTPS will encrypt it first with TLS.

## Resources

- https://docs.docker.com/learn/content/what-is-a-container/?path=get-started-with-docker-containers#containers-versus-virtual-machines
- https://howhttpworks.com/guides/https-and-tls - How HTTP and TSL work together
- https://nginx.org/en/docs/http/configuring_https_servers.html - SSL in nginx
- https://oneuptime.com/blog/post/2026-01-16-docker-mysql-mariadb/view
- https://habib-mote.gitbook.io/learn-docker-fast
- https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables
- https://www.youtube.com/watch?v=QkapYCIa8-c
- https://community.hetzner.com/tutorials/dockerizing-mariadb-with-alpine-linux/
- https://oneuptime.com/blog/post/2026-03-31-mysql-configure-my-cnf/view
- https://mariadb.com/docs/server/mariadb-quickstart-guides/installing-mariadb-server-guide
- https://wiki.alpinelinux.org/wiki/MariaDB?__goaway_challenge=cookie&__goaway_id=ebe325d2707c4aab39a8da489e350d99
- https://medium.com/@shrikeh/setting-up-nginx-and-php-fpm-in-docker-with-unix-sockets-6fdfbdc19f91
- https://www.inanzzz.com/index.php/post/q31r/using-unix-socket-for-php-fpm-and-nginx-docker-setup
- https://stackoverflow.com/questions/47056062/how-to-connect-nginx-to-php-fpm-using-unix-socket-in-docker
- https://stackoverflow.com/questions/22111060/what-is-the-difference-between-expose-and-publish-in-docker
- https://docs.docker.com/compose/how-tos/startup-order/
- https://docs.docker.com/build/building/best-practices/#entrypoint
- https://docs.docker.com/engine/swarm/secrets/ - Docker secrets
