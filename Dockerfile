# syntax=docker/dockerfile:1
FROM alpine:3.25
COPY ./entrypoint.sh /entrypoint.sh
LABEL maintainer="Dellear <dellear66@gmail.com>"
ENV TZ=Asia/Shanghai \
    LANG=zh_CN.UTF-8 \
    PS1="\u@\h:\w# " \
    REPO_URL=git@gitee.com:dellear/check-jd-stock.git

# Gitee 部署公钥对应的私钥通过 BuildKit secret（id=gitee_ssh_key）传入，写到 /root/.ssh 供构建和运行时拉取代码
RUN --mount=type=secret,id=gitee_ssh_key,required=true \
    sed -i 's/dl-cdn.alpinelinux.org/mirrors.aliyun.com/g' /etc/apk/repositories \
    && apk update -f \
    && apk upgrade \
    && apk add --no-cache -f bash \
                            tzdata \
                            curl \
                            nodejs \
                            npm \
                            git \
                            openssh-client \
    && ln -sf /usr/share/zoneinfo/$TZ /etc/localtime \
    && echo $TZ > /etc/timezone \
    && mkdir -p /root/.ssh \
    && chmod 700 /root/.ssh \
    && tr -d '\r' < /run/secrets/gitee_ssh_key | awk 1 > /root/.ssh/gitee_deploy_key \
    && chmod 600 /root/.ssh/gitee_deploy_key \
    && printf 'Host gitee.com\n  IdentityFile /root/.ssh/gitee_deploy_key\n  IdentitiesOnly yes\n  StrictHostKeyChecking accept-new\n' > /root/.ssh/config \
    && chmod 600 /root/.ssh/config \
    && git clone "$REPO_URL" /workspace \
    && npm config set registry https://registry.npmmirror.com \
    && rm -rf /var/cache/apk/* \
    && chmod +x /entrypoint.sh
WORKDIR /workspace

ENTRYPOINT ["/entrypoint.sh"]
