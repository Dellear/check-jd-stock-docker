FROM alpine:3.25
COPY ./entrypoint.sh /entrypoint.sh
LABEL maintainer="Dellear <dellear66@gmail.com>"
ENV TZ=Asia/Shanghai \
    LANG=zh_CN.UTF-8 \
    PS1="\u@\h:\w# " \
    REPO_URL=https://gitee.com/dellear/check-jd-stock.git

RUN sed -i 's/dl-cdn.alpinelinux.org/mirrors.aliyun.com/g' /etc/apk/repositories \
    && apk update -f \
    && apk upgrade \
    && apk add --no-cache -f bash \
                            tzdata \
                            curl \
                            nodejs \
                            npm \
                            git \
    && ln -sf /usr/share/zoneinfo/$TZ /etc/localtime \
    && echo $TZ > /etc/timezone \
    && git clone "$REPO_URL" /workspace \
    && npm config set registry https://registry.npmmirror.com \
    && cd /workspace/scripts \
    && npm install \
    && npm cache clean --force \
    && rm -rf /var/cache/apk/* \
    && chmod +x /entrypoint.sh
WORKDIR /workspace

ENTRYPOINT ["/entrypoint.sh"]
