# 714 Skate Co. - Premium Streetwear Website

A modern 3D-enabled website showcasing skateboard culture and premium streetwear with DTG/DTF printing focus.

## 🛹 Features

- **3D Interactive Elements**: Skateboard model viewer with Google's model-viewer
- **Responsive Design**: Mobile-first approach with smooth animations
- **Orange County Aesthetic**: Skateboard culture meets modern web design
- **Product Showcase**: T-shirts, hoodies, sweatpants, and skateboard decks
- **DTG/DTF Focus**: Highlighting premium printing techniques

## 🎨 Design Elements

### Color Palette
- Primary Orange: `#FF6B35`
- Secondary Orange: `#FF8C42`  
- Accent Yellow: `#FFD23F`
- Dark Charcoal: `#1A1A1A`
- Skateboard Blue: `#4A90A4`
- Sunset Purple: `#6A4C93`

### Typography
- Primary: Oswald (headers, bold elements)
- Secondary: Open Sans (body text)

### Layout Sections
1. **Navigation**: Fixed header with mobile hamburger menu
2. **Hero**: 3D skateboard model with animated text
3. **Products**: Grid showcase of apparel categories
4. **Features**: DTG/DTF quality highlights
5. **About**: Brand story and statistics
6. **Contact**: Call-to-action with social links

## 🚀 Quick Setup

1. Extract all files to your web directory
2. Ensure you have these files:
   - `index.html`
   - `styles.css`
   - `script.js`
   - `assets/` folder for images and 3D models

3. For 3D model to work, serve over HTTP (not file://)
   ```bash
   # Python 3
   python -m http.server 8000
   
   # Node.js
   npx serve .
   
   # PHP
   php -S localhost:8000
   ```

4. Visit `http://localhost:8000`

## 📱 Mobile Responsive

- Hamburger navigation on mobile
- Touch-friendly interactions
- Optimized 3D model sizing
- Stack layout for smaller screens

## 🛠 Customization

### Adding Your Products
Replace placeholder images in the product grid:
- `assets/tshirt-mockup.jpg`
- `assets/hoodie-mockup.jpg`
- `assets/sweatpants-mockup.jpg`
- `assets/skateboard-mockup.jpg`

### 3D Model
Replace `assets/skateboard.glb` with your own 3D model. Supported formats:
- GLB (recommended)
- GLTF
- OBJ (with materials)

### Branding
Update the navigation brand name and colors in `styles.css`:
```css
:root {
    --primary-orange: #YOUR_COLOR;
    --secondary-orange: #YOUR_COLOR;
}
```

## 🎯 Performance

- Optimized images and fonts
- Lazy-loaded 3D models
- Minimal JavaScript for animations
- CSS Grid and Flexbox for layout

## 📦 Production Ready

- SEO-friendly HTML structure
- Accessibility features
- Cross-browser compatibility
- Progressive enhancement for 3D

## 🔧 Browser Support

- Chrome/Edge: Full 3D support
- Firefox: Full 3D support  
- Safari: Model-viewer supported
- Mobile: Touch controls enabled

---

**Created for skateboard culture enthusiasts who want a modern web presence with cutting-edge 3D technology.**