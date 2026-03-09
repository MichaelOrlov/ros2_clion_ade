## CLion ADE image

This project provides a CLion [ADE](https://gitlab.com/ApexAI/ros2-ade) image specialized for ROS 2 development.
It includes all necessary tools and configurations to facilitate ROS 2 development within the CLion IDE inside
[ADE](https://gitlab.com/ApexAI/ros2-ade) dockers environment.  

## Prerequisites

1. You need to install [ADE](https://ade-cli.readthedocs.io/en/latest/index.html) and create
your [ADE home](https://ade-cli.readthedocs.io/en/latest/usage.html), which will be assumed to be
`~/ade-home`. Please refer to the [ADE documentation](https://ade-cli.readthedocs.io/en/latest/index.html) for detailed
instructions on how to set up ADE and create your ADE home.
2. You will need to use CLion ADE image within the [ros2-ade](https://gitlab.com/ApexAI/ros2-ade), so you should have
the ros2-ade base image build and ready to run. You can follow the instructions in
the [ros2-ade documentation](https://gitlab.com/ApexAI/ros2-ade/-/blob/master/README.md) to get started with ros2-ade.

## Building CLion ADE image locally

To build locally run the following commands:

Add the CLion version you want to build in the `CLION_VERSION` variable:

```shell
CLION_VERSION=2025.3.3
```

Prepare CLion ADE sources using the provided script:

```shell
./build_opt_clion.sh $CLION_VERSION
```

or you can directly specify the CLion version for the script as a parameter:

```shell
./build_opt_clion.sh 2025.3.3
```

Note: The `build_opt_clion.sh` script will download the specified CLion version, extract it, and prepare the necessary
files for building the CLion ADE image. The script will store the CLion files to the `_opt_clion` subdirectory, which is
used as the build context for the Docker image.

Then build the CLion ADE image using the following `docker build` command:

```shell
docker build -t ros2_clion:2025.3.3 .
```

## Using CLion ADE image

To use the CLion ADE image, you will need to add a line

```
  ros2_clion:2025.3.3
```

into your default `.aderc` file in section `export ADE_IMAGES=` to include the CLion ADE image in your ADE environment.
This will allow you to easily run the CLion ADE container inside the `ade` Docker environment.
Note: You should add the CLion ADE image after the ros2-ade base image, for instance, `ros2-ade::rolling` in the
`.aderc` file to ensure that the CLion ADE image can properly inherit from the ros2-ade base image.

After adding the CLion ADE image to your `.aderc` file, you can run the CLion inside ADE container using the
following command:

```shell
ros2_clion
```
