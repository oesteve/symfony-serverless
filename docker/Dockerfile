# Use Amazon Linux 2023 base image (newer, better support for modern PHP)
FROM public.ecr.aws/lambda/provided:al2023.2026.02.18.07 AS builder


ARG lambda_runtime_path="/var/runtime"


# Install PHP 8.3 and extensions
RUN dnf install -y \
    php-cli \
    php-common \
    php-bcmath \
    php-bz2 \
    php-curl \
    php-mbstring \
    php-mysqli \
    php-xml \
    php-zip \
    php-devel \
    unzip \
    zip \
    openssl

# Install Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/bin --filename=composer

# Install pie
RUN curl -fL --output /tmp/pie.phar https://github.com/php/pie/releases/latest/download/pie.phar \
  && mv /tmp/pie.phar /usr/local/bin/pie \
  && chmod +x /usr/local/bin/pie

RUN pie install xdebug/xdebug && find /etc/php.d -name "*xdebug.ini" -exec mv {} {}.disabled \;

# Prepare runtime files
COPY docker/runtime/bootstrap ${lambda_runtime_path}
RUN chmod 0755 ${lambda_runtime_path}/bootstrap

WORKDIR /app

COPY . /app

ENV APP_ENV=prod

RUN ./bin/console cache:clear

CMD [ "index.handler" ]
