# Stage 1: Builder - install CPU-only torch and remaining dependencies
FROM public.ecr.aws/lambda/python:3.12 AS builder

ENV PIP_NO_CACHE_DIR=1

COPY requirements.txt .
RUN pip install --upgrade pip && \
    pip install --index-url https://download.pytorch.org/whl/cpu torch --target /staging_deps && \
    pip install --index-url https://download.pytorch.org/whl/cpu --extra-index-url https://pypi.org/simple -r requirements.txt --target /staging_deps && \
    pip install --force-reinstall --no-deps --index-url https://download.pytorch.org/whl/cpu torch --target /staging_deps && \
    rm -rf /staging_deps/nvidia* /staging_deps/triton*

# Stage 2: Runtime - Lambda Python base image
FROM public.ecr.aws/lambda/python:3.12 AS runtime

COPY --from=builder /staging_deps ${LAMBDA_TASK_ROOT}
COPY . ${LAMBDA_TASK_ROOT}

# Ensure no local secrets or virtual environments are baked into the image
RUN rm -rf ${LAMBDA_TASK_ROOT}/.env ${LAMBDA_TASK_ROOT}/.venv ${LAMBDA_TASK_ROOT}/venv

CMD ["main.handler"]