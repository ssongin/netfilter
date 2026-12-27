FROM python:3.13-slim-bookworm@sha256:e7eb637a371cde6969075753238611dfda78dc9eeea4b5790708ebf4f1addee7

RUN apt-get update \
    && apt-get install -y --no-install-recommends openssh-client \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir --root-user-action=ignore \
    ansible-core==2.22.1 \
    ansible-lint==26.11.1 \
    bcrypt==5.0.0 \
    jsonschema==4.26.0

WORKDIR /workspace

RUN mkdir -p /root/.ssh /run/netfilter/ssh \
    && chmod 700 /root/.ssh /run/netfilter/ssh

CMD ["sleep", "infinity"]
