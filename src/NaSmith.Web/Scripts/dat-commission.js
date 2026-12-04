(function () {
    "use strict";

    var form = document.getElementById("dat-commission");
    var brief = document.getElementById("brief");
    var count = document.getElementById("dem-brief");
    var files = document.getElementById("anh-tham-chieu");
    var previews = document.getElementById("xem-truoc-anh");
    var submit = document.getElementById("gui-yeu-cau");
    var urls = [];

    function countBrief() {
        count.textContent = brief.value.length + " / 4000 ký tự";
    }

    function clearPreviews() {
        urls.forEach(function (url) { URL.revokeObjectURL(url); });
        urls.length = 0;
        previews.textContent = "";
    }

    brief.addEventListener("input", countBrief);
    countBrief();
    files.addEventListener("change", function () {
        clearPreviews();
        if (files.files.length > 5) return;
        Array.prototype.forEach.call(files.files, function (file) {
            if ((file.type !== "image/jpeg" && file.type !== "image/png") || file.size > 5 * 1024 * 1024) return;
            var url = URL.createObjectURL(file);
            var figure = document.createElement("figure");
            var img = document.createElement("img");
            figure.className = "order-mat";
            img.alt = file.name;
            img.src = url;
            urls.push(url);
            figure.appendChild(img);
            previews.appendChild(figure);
        });
    });

    form.addEventListener("submit", function (event) {
        if (submit.disabled) {
            event.preventDefault();
            return;
        }
        submit.disabled = true;
    });
    window.addEventListener("pageshow", function () { submit.disabled = false; });
}());
