/* =============================================
   AVIRAL BAJPAI PORTFOLIO — JAVASCRIPT
   ============================================= */

'use strict';

/* ---------- NAVBAR SCROLL BEHAVIOUR ---------- */
const navbar = document.getElementById('navbar');

const updateNavbar = () => {
  if (window.scrollY > 40) {
    navbar.classList.add('scrolled');
  } else {
    navbar.classList.remove('scrolled');
  }
};

window.addEventListener('scroll', updateNavbar, { passive: true });
updateNavbar(); // run once on load

/* ---------- ACTIVE NAV LINK ---------- */
const sections = document.querySelectorAll('section[id]');
const navLinks = document.querySelectorAll('.nav-links a');

const setActiveNavLink = () => {
  let currentId = '';
  sections.forEach(section => {
    const top = section.offsetTop - 120;
    if (window.scrollY >= top) {
      currentId = section.id;
    }
  });
  navLinks.forEach(link => {
    link.classList.remove('active');
    if (link.getAttribute('href') === `#${currentId}`) {
      link.classList.add('active');
    }
  });
};

window.addEventListener('scroll', setActiveNavLink, { passive: true });
setActiveNavLink();

/* ---------- HAMBURGER MENU ---------- */
const hamburger = document.getElementById('hamburger');
const mobileMenu = document.getElementById('mobile-menu');

hamburger.addEventListener('click', () => {
  const isOpen = hamburger.classList.toggle('open');
  hamburger.setAttribute('aria-expanded', isOpen.toString());
  mobileMenu.classList.toggle('open', isOpen);
  document.body.style.overflow = isOpen ? 'hidden' : '';
});

// Close mobile menu on link click
mobileMenu.querySelectorAll('a').forEach(link => {
  link.addEventListener('click', () => {
    hamburger.classList.remove('open');
    hamburger.setAttribute('aria-expanded', 'false');
    mobileMenu.classList.remove('open');
    document.body.style.overflow = '';
  });
});

// Close on outside click
document.addEventListener('click', (e) => {
  if (!navbar.contains(e.target) && !mobileMenu.contains(e.target)) {
    hamburger.classList.remove('open');
    hamburger.setAttribute('aria-expanded', 'false');
    mobileMenu.classList.remove('open');
    document.body.style.overflow = '';
  }
});

/* ---------- SCROLL ANIMATIONS (Intersection Observer) ---------- */
const animatedEls = document.querySelectorAll('.fade-up, .fade-left, .fade-right');

const observerOptions = {
  threshold: 0.12,
  rootMargin: '0px 0px -40px 0px'
};

const observer = new IntersectionObserver((entries) => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      entry.target.classList.add('visible');
      observer.unobserve(entry.target); // animate once
    }
  });
}, observerOptions);

animatedEls.forEach(el => observer.observe(el));

/* ---------- SMOOTH ANCHOR SCROLLING (polyfill for older Safari) ---------- */
document.querySelectorAll('a[href^="#"]').forEach(anchor => {
  anchor.addEventListener('click', function (e) {
    const targetId = this.getAttribute('href');
    if (targetId === '#') return;
    const target = document.querySelector(targetId);
    if (target) {
      e.preventDefault();
      const top = target.getBoundingClientRect().top + window.scrollY - 72;
      window.scrollTo({ top, behavior: 'smooth' });
    }
  });
});

/* ---------- CONTACT FORM ---------- */
const contactForm = document.getElementById('contact-form');
const formSuccess = document.getElementById('form-success');

if (contactForm) {
  contactForm.addEventListener('submit', function (e) {
    e.preventDefault();

    const name    = document.getElementById('form-name').value.trim();
    const email   = document.getElementById('form-email').value.trim();
    const message = document.getElementById('form-message').value.trim();

    // Simple validation
    if (!name || !email || !message) {
      shakeForm();
      return;
    }

    if (!isValidEmail(email)) {
      shakeField(document.getElementById('form-email'));
      return;
    }

    // Simulate submission (backend-ready structure)
    const submitBtn = document.getElementById('contact-submit-btn');
    submitBtn.disabled = true;
    submitBtn.innerHTML = '<i class="ph ph-circle-notch ph-spin"></i> Sending...';

    setTimeout(() => {
      contactForm.reset();
      submitBtn.disabled = false;
      submitBtn.innerHTML = '<i class="ph ph-paper-plane-tilt"></i> Send Message';
      formSuccess.style.display = 'block';

      setTimeout(() => {
        formSuccess.style.display = 'none';
      }, 5000);
    }, 1200);
  });
}

function isValidEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function shakeField(field) {
  field.style.borderColor = '#ef4444';
  field.classList.add('shake');
  setTimeout(() => {
    field.style.borderColor = '';
    field.classList.remove('shake');
  }, 600);
}

function shakeForm() {
  contactForm.style.animation = 'shake 0.4s ease';
  setTimeout(() => { contactForm.style.animation = ''; }, 400);
}

/* ---------- SKILL TAG HOVER TOOLTIP ---------- */
// Optional: skill tags get a subtle highlight ripple on hover
document.querySelectorAll('.skill-tag').forEach(tag => {
  tag.addEventListener('mouseenter', function () {
    this.style.transform = 'scale(1.04)';
  });
  tag.addEventListener('mouseleave', function () {
    this.style.transform = '';
  });
});

/* ---------- HERO TYPING EFFECT (tagline) ---------- */
const taglines = [
  'Builder · Developer · Problem Solver',
  'AI/ML Enthusiast · Cloud Explorer',
  'Team Leader · Goal Focused · Curious'
];

const taglineEl = document.querySelector('.hero-tagline');

if (taglineEl) {
  let tagIndex = 0;
  let charIndex = 0;
  let isDeleting = false;
  let typingTimer;

  // Preserve original text for first tagline
  const rawTaglines = [
    'Builder · Developer · Problem Solver',
    'AI / ML Enthusiast · Cloud Explorer',
    'Team Leader · Goal Focused · Curious'
  ];

  const typeWriter = () => {
    const current = rawTaglines[tagIndex];
    const displayed = isDeleting
      ? current.slice(0, charIndex - 1)
      : current.slice(0, charIndex + 1);

    taglineEl.textContent = displayed;
    charIndex = isDeleting ? charIndex - 1 : charIndex + 1;

    let delay = isDeleting ? 40 : 70;

    if (!isDeleting && charIndex > current.length) {
      delay = 2800;
      isDeleting = true;
    } else if (isDeleting && charIndex === 0) {
      isDeleting = false;
      tagIndex = (tagIndex + 1) % rawTaglines.length;
      delay = 400;
    }

    typingTimer = setTimeout(typeWriter, delay);
  };

  // Start typing after hero loads
  setTimeout(typeWriter, 1600);
}

/* ---------- KEYBOARD NAVIGATION ---------- */
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') {
    hamburger.classList.remove('open');
    hamburger.setAttribute('aria-expanded', 'false');
    mobileMenu.classList.remove('open');
    document.body.style.overflow = '';
  }
});

/* ---------- PERFORMANCE: Prefers Reduced Motion ---------- */
const mediaQuery = window.matchMedia('(prefers-reduced-motion: reduce)');

if (mediaQuery.matches) {
  // Immediately show all animated elements
  animatedEls.forEach(el => el.classList.add('visible'));
  // Stop typing effect
  clearTimeout(window.typingTimer);
}

/* ---------- YEAR IN FOOTER ---------- */
const copyEl = document.querySelector('.footer-copy');
if (copyEl) {
  const year = new Date().getFullYear();
  copyEl.innerHTML = `© ${year} <span>Aviral Bajpai</span>. All rights reserved.`;
}
