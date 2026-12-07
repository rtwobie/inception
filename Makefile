SRCS := srcs

all: up

up:
	# Start Containers and Run (build images if not already built)
	@docker-compose -f $(SRCS)/docker-compose.yml up -d

down:
	@docker-compose -f $(SRCS)/docker-compose.yml down

start:
	@docker-compose -f $(SRCS)/docker-compose.yml start

stop:
	@docker-compose -f $(SRCS)/docker-compose.yml stop

clean:
	@docker-compose -f $(SRCS)/docker-compose.yml down -v --rmi all

rebuild:
	${MAKE} clean
	${MAKE} all

.PHONY: all up down start stop clean rebuild
