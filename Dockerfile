FROM ros:humble-ros-base AS source-preparer
WORKDIR /ws
COPY . .
RUN git submodule update --init --recursive src/ldlidar_stl_ros2
RUN mkdir -p /pkgs && cd /ws/src && find . -name "package.xml" -exec cp --parents {} /pkgs/ \;

FROM ros:humble-ros-base AS runtime-base
WORKDIR /ros2_ws
COPY --from=source-preparer /pkgs ./src
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update &&  \
    apt-get install -y --no-install-recommends libudev1 ros-${ROS_DISTRO}-rmw-cyclonedds-cpp && \
    rosdep update && \
    rosdep install --from-paths src --ignore-src -r -y --rosdistro ${ROS_DISTRO} --dependency-types=exec --as-root="apt:false" && \
    apt-get clean && rm -rf src /root/.ros/rosdep /var/lib/apt/lists/*

FROM runtime-base AS builder
COPY --from=source-preparer /ws/src ./src
RUN apt-get update && \
    apt-get install -y --no-install-recommends libudev-dev && \
    rosdep update && \
    rosdep install --from-paths src --ignore-src -r -y --rosdistro ${ROS_DISTRO} \
     --dependency-types=build --dependency-types=buildtool --dependency-types=build_export && \
    . /opt/ros/${ROS_DISTRO}/setup.sh && \
    MAKEFLAGS="-j2" colcon build \
        --parallel-workers 2 \
        --cmake-args \
        -DBUILD_SHARED_LIBS=ON \
        -DDEPTHAI_ENABLE_DEVICE_RVC4_FW=OFF \
        -DDEPTHAI_BUILD_EXAMPLES=OFF && \
    rm -rf /var/lib/apt/lists/*

FROM runtime-base AS runtime
COPY --from=builder /ros2_ws/install ./install
COPY --chmod=755 <<'EOF' /entrypoint.sh
#!/bin/bash
set -e
source /opt/ros/${ROS_DISTRO}/setup.bash
source /ros2_ws/install/setup.bash
exec "$@"
EOF

ENTRYPOINT ["/entrypoint.sh"]
CMD ["ros2", "launch", "mentorpi_simulation", "display.launch.py"]