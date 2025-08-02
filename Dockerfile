# Use the official Node.js 14 image as the base image
FROM node:21-alpine3.18 as build

# Set the working directory in the container
WORKDIR /app

# Copy the package.json and package-lock.json files to the working directory
COPY package.json package-lock.json ./

# Install the current Angular CLI with force or legacy-peer-deps flags
RUN npm install -g @angular/cli@20.1.4 --legacy-peer-deps

# Install project dependencies
RUN npm install --legacy-peer-deps

# Copy the entire Angular project to the working directory in the container
COPY . .

# Build the Angular app for production with AOT compilation
RUN ng build

# Use Nginx as the web server to serve the Angular app
FROM nginx:alpine

# Remove the default Nginx configuration
RUN rm /etc/nginx/conf.d/default.conf

# Copy your custom nginx configuration file to Nginx conf.d directory
COPY nginx/nginx.conf /etc/nginx/conf.d

# Copy the built Angular app from the previous stage to the Nginx server directory
COPY --from=build /home/alisangare/WorkSpace/frontendtest/dist/frontendtest/browser /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# Start Nginx when the container starts
CMD ["nginx", "-g", "daemon off;"]