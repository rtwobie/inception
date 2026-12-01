SRCS := srcs

all: up

up:
	@docker-compose -f $(SRCS)/docker-compose.yml up -d

down:
	@docker-compose -f $(SRCS)/docker-compose.yml down

start:
	@docker-compose -f $(SRCS)/docker-compose.yml start

stop:
	@docker-compose -f $(SRCS)/docker-compose.yml stop

status:
	@docker-compose -f $(SRCS)/docker-compose.yml ps

reset: down
	@docker-compose -f $(SRCS)/docker-compose.yml down -v --rmi all

re:
	${MAKE} reset
	${MAKE} all

.PHONY: all up down start stop status reset re
