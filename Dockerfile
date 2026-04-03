# Use Node.js base image for production
FROM node:20-slim

# Set working directory inside the container
WORKDIR /app

# Copy package files and install all dependencies (including devDependencies for building)
COPY package*.json ./
RUN npm install

# Copy the rest of the source code
COPY . .

# Build the frontend (Vite) into the 'dist' folder
RUN npm run build

# Set environment to production
ENV NODE_ENV=production

# Cloud Run injects a PORT environment variable, our server is updated to use it.
# We expose a common port, though Cloud Run will override this.
EXPOSE 8080

# Start the server using the updated start command (tsx server.ts)
CMD ["npm", "start"]
