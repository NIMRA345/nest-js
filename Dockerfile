# Stage 1: Build the app
FROM node:20-alpine AS builder

# Install pnpm globally
RUN npm install -g pnpm

# Set working directory
WORKDIR /app

# Copy package.json and pnpm-lock.yaml first
COPY package.json pnpm-lock.yaml ./

# Install dependencies (all, including dev)
RUN pnpm install --frozen-lockfile

# Copy the rest of the project
COPY . .

# Build the NestJS app
RUN pnpm build



# Remove devDependencies (very important)
RUN pnpm prune --prod


# Stage 2: Run the app in production
FROM node:20-alpine AS runner

WORKDIR /app

# Copy only production dependencies and built app
COPY package.json pnpm-lock.yaml ./
COPY --from=builder /app/node_modules ./node_modules  
COPY --from=builder /app/dist ./dist

# Set environment
ENV NODE_ENV=production

# Run the app
CMD ["node", "dist/main.js"]
