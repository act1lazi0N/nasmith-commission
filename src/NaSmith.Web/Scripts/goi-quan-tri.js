(function () {
    "use strict";
    var nutThem = document.getElementById("them-tuy-chon");
    var mau = document.getElementById("mau-tuy-chon");
    var danhSach = document.getElementById("dong-tuy-chon");
    if (!nutThem || !mau || !danhSach) return;

    nutThem.addEventListener("click", function () {
        var dong = mau.content.cloneNode(true);
        var ten = dong.querySelector("input");
        danhSach.appendChild(dong);
        ten.focus();
    });
})();
