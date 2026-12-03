(function () {
    if (!("IntersectionObserver" in window) || window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
        return;
    }

    var quanSat = new IntersectionObserver(function (cacMuc) {
        cacMuc.forEach(function (muc) {
            if (muc.isIntersecting) {
                muc.target.classList.remove("cho-hien");
                muc.target.classList.add("da-hien");
                quanSat.unobserve(muc.target);
            }
        });
    });

    var dayKhungNhin = window.innerHeight;
    var cacMucBenDuoi = Array.from(document.querySelectorAll(".trien-lam [data-hien-dan]")).filter(function (muc) {
        return muc.getBoundingClientRect().top >= dayKhungNhin;
    });
    cacMucBenDuoi.forEach(function (muc) {
        muc.classList.add("cho-hien");
        quanSat.observe(muc);
    });
})();
