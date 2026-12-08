#!/usr/bin/env python

"""Delete rabbitmq queue"""

import click
import pika


@click.command(help="Delete rabbitmq queue")
@click.option("-n", "--name", multiple=True, help="queue name")
def main(name: list[str]) -> None:
    params = pika.URLParameters("amqp://mmb:mmb@mq.mmbang.me:15673/mmb")
    connection = pika.BlockingConnection(params)
    channel = connection.channel()
    for q in name:
        channel.queue_delete(queue=q)
    connection.close()


if __name__ == "__main__":
    main()
