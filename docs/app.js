// Wesal | وصال — Ambient golden particles, 3D tilt, scroll reveal, and 3D phone carousel.
(function () {
  const prefersReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // 1. Scroll-reveal animations
  const reveals = document.querySelectorAll('.reveal');
  if ('IntersectionObserver' in window && !prefersReduced) {
    const io = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            entry.target.classList.add('is-visible');
            io.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.12 }
    );
    reveals.forEach((el) => io.observe(el));
  } else {
    reveals.forEach((el) => el.classList.add('is-visible'));
  }

  // 2. Smooth 3D perspective tilt on hero phone & Story card
  if (!prefersReduced) {
    document.querySelectorAll('[data-tilt-stage]').forEach((stage) => {
      const card = stage.querySelector('[data-tilt-card]');
      if (!card) return;

      stage.addEventListener('pointermove', (e) => {
        const rect = stage.getBoundingClientRect();
        const x = (e.clientX - rect.left) / rect.width - 0.5;
        const y = (e.clientY - rect.top) / rect.height - 0.5;
        card.style.animation = 'none';
        card.style.transform = `rotateY(${x * 20}deg) rotateX(${-y * 16}deg) scale(1.02)`;
      });

      stage.addEventListener('pointerleave', () => {
        card.style.transform = '';
        card.style.animation = '';
      });
    });
  }

  // 3. Auto-cycling 3D Phone Screen Carousel
  const slides = Array.from(document.querySelectorAll('#phone-carousel .phone-slide'));
  const dots = Array.from(document.querySelectorAll('#carousel-dots .carousel-dot'));
  if (slides.length > 0 && dots.length === slides.length) {
    let current = 0;
    let timer = null;

    function showSlide(index) {
      current = (index + slides.length) % slides.length;
      slides.forEach((s, i) => s.classList.toggle('is-active', i === current));
      dots.forEach((d, i) => d.classList.toggle('is-active', i === current));
    }

    function restartAuto() {
      if (timer) clearInterval(timer);
      if (!prefersReduced) {
        timer = setInterval(() => showSlide(current + 1), 3400);
      }
    }

    dots.forEach((dot) => {
      dot.addEventListener('click', () => {
        const idx = Number(dot.getAttribute('data-index') || 0);
        showSlide(idx);
        restartAuto();
      });
    });

    restartAuto();
  }

  // 4. Drifting golden starfield particles on canvas
  const canvas = document.getElementById('ambient-canvas');
  if (!canvas || prefersReduced) return;
  const ctx = canvas.getContext('2d');
  if (!ctx) return;

  let width = 0;
  let height = 0;
  let particles = [];

  function resize() {
    width = canvas.width = window.innerWidth;
    height = canvas.height = window.innerHeight;
    const count = Math.min(54, Math.max(24, Math.floor(width / 26)));
    particles = Array.from({ length: count }, () => ({
      x: Math.random() * width,
      y: Math.random() * height,
      r: Math.random() * 1.6 + 0.5,
      vx: (Math.random() - 0.5) * 0.18,
      vy: -Math.random() * 0.25 - 0.06,
      a: Math.random() * 0.45 + 0.12,
    }));
  }

  function frame() {
    ctx.clearRect(0, 0, width, height);
    for (const p of particles) {
      p.x += p.vx;
      p.y += p.vy;
      if (p.y < -6) {
        p.y = height + 6;
        p.x = Math.random() * width;
      }
      if (p.x < -6) p.x = width + 6;
      if (p.x > width + 6) p.x = -6;

      ctx.beginPath();
      ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
      ctx.fillStyle = `rgba(228, 204, 143, ${p.a})`;
      ctx.fill();
    }
    requestAnimationFrame(frame);
  }

  resize();
  window.addEventListener('resize', resize, { passive: true });
  frame();
})();
