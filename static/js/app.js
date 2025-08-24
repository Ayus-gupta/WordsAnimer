const { createApp } = Vue;

createApp({
  data() {
    return {
      colors: [
        'rgba(237, 10, 10, 1)',
        'rgba(215, 0, 86, 0.61)',
        'rgba(86, 58, 158, 0.74)',
        'rgba(255, 247, 0, 1)',
        'rgba(228, 0, 206, 1)',
        'rgba(238, 58, 14, 1)',
        'rgb(108, 205, 244)',
        'rgba(9, 137, 3, 1)'
      ],
      currentColor: 'rgba(26, 18, 255, 0.57)',
      letter: ''
    };
  },
  mounted() {
    // ✅ Load saved theme color from localStorage if exists
    const savedColor = localStorage.getItem("themeColor");
    if (savedColor) {
      this.currentColor = savedColor;
    }
  },
  methods: {
    changethem() {
      // ✅ Correct way to pick random index
      const randomIndex = Math.floor(Math.random() * this.colors.length);
      this.currentColor = this.colors[randomIndex];

      // ✅ Save theme in localStorage
      localStorage.setItem("themeColor", this.currentColor);
    },
    animateTheme() {
      // ✅ Animate theme change several times
      let count = 0;
      const interval = setInterval(() => {
        this.changethem();
        count++;
        if (count >= 10) { // change 10 times then stop
          clearInterval(interval);
        }
      }, 200); // changes every 200ms
    },
    message() {
      alert("Button clicked! Form will be submitted.");
    }
  }
}).mount('#app');
