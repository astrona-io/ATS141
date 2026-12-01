# Welcome To The Course

Welcome, and thank you for joining. Docker Fundamentals teaches you to run, build, publish and combine containers with Docker. You work on a real Linux machine from the first module, and you see the real output of every command.

This page tells you who the course is for, what you will be able to do, and how the course works. Read it once before you start. It takes about five minutes.

## Who this course is for

This course is for people who have never used Docker. You do not need to know what a container is. You need only three skills: open a terminal, move between folders with `cd` and `ls`, and edit a text file. The course explains every other term the first time it appears.

Docker Fundamentals has six domains, and each domain is its own course. This domain is Multi-Container Apps, and it carries 20% of the whole course. There is no certification exam at the end. The labs and the knowledge checks show you, and the platform, what you can already do.

## What you will be able to do

When you finish this domain, you will be able to:

- Create a user-defined bridge network, connect containers to it, and reach one container from another by its name.
- Write a Compose file with services, images, ports, environment variables, volumes and depends_on.
- Run an app with docker compose up, ps, logs and exec, set values with .env and env_file, and remove it with docker compose down -v.
- Build images that use pinned official base images, run as a non-root user and hold no secrets, and clean a host with docker system prune.

## Words you will see

A few words come back on almost every page. The course uses the real Docker terms, because these are the words you meet in the documentation, in error messages and at work.

- **Container:** a normal Linux process that runs with its own view of files, network and process list, so it cannot see the rest of the machine.
- **Image:** a read-only package with the files and settings a container starts from.
- **Docker Engine:** the program that builds images and runs containers on a Linux machine. Its background process is called `dockerd`, the Docker daemon.
- **Docker CLI:** the `docker` command. It sends your request to Docker Engine and prints the answer.
- **Registry:** a server that stores images, such as Docker Hub. You pull images from it and push your own images to it.

Each module defines the other terms it needs, such as volume, Dockerfile or Compose, when they first appear.

## Names in the examples

The examples use short, plain names such as `web`, `db` and `cache`, so the name tells you what the container does. In a lab, every name gets a number at the end, for example `web-141-0101`. The number belongs to that lab only, so two labs never use the same container, image or volume name.

## How the course is laid out

The domain is one section with several modules, and each module covers one topic. A module has four kinds of pages. The landing page lists the goals, what you should know first and the order of the parts. The parts do the real teaching, one idea per part. A graded lab comes right after the part it practises. The summary page closes the module, and a short knowledge check follows it.

A module with a lab also comes with a playground. A playground is a private, ungraded practice machine. You use it to follow the hands-on steps in the parts. Labs run on their own separate machine, so you can try things in the playground without any risk to your lab score. A few modules teach ideas only; they have no playground or lab and end with a longer knowledge check.

Every playground and every lab is a QEMU virtual machine that runs Ubuntu 24.04 Linux. QEMU is a program that runs a complete operating system on your computer. Docker Engine runs inside that machine, so nothing you do in the course changes the Docker setup of your own computer.

## How to read a page

Each part reads like a short chapter of a book. It first says why a feature exists, then shows how to use it, one command at a time, with the real output. It always ends by showing how to clean up what you made. You run each command yourself and compare your output with the output on the page. Your output will have other IDs and times; that is normal. Allow about 15 minutes per part, including the hands-on steps.

Each part ends with a "Common pitfalls" box. It lists the mistakes beginners make most often with that topic.

When you reach a lab, try to solve the task on your own first. The task says what you start with, what to do and how you know you are done. The platform checks the machine when you submit. Open the solution only when you are done or truly stuck. It shows each step with its output, and some labs add a page that explains why each step works and a page with common mistakes.

Ready? The next page shows you how to set up your machine for the course.
