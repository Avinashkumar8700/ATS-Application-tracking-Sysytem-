/* ============================================
   ATS Global JavaScript
   ============================================ */

// ---- TOAST NOTIFICATION ----
function showToast(message, type) {
    type = type || 'info';
    var icons = { success: 'fa-check-circle', error: 'fa-times-circle', warning: 'fa-exclamation-triangle', info: 'fa-info-circle' };
    var icon = icons[type] || icons.info;
    var html = '<div class="ats-toast ' + type + '">' +
        '<i class="fas ' + icon + ' toast-icon"></i>' +
        '<span class="toast-msg">' + message + '</span>' +
        '<i class="fas fa-times toast-close"></i></div>';
    var $t = $(html).appendTo('#toast-container');
    $t.find('.toast-close').on('click', function () { $t.remove(); });
    setTimeout(function () { $t.fadeOut(300, function () { $t.remove(); }); }, 4000);
}

// ---- AJAX HELPER ----
function ajaxPost(url, data, onSuccess, onError) {
    $.ajax({
        url: url,
        type: 'POST',
        contentType: 'application/json; charset=utf-8',
        dataType: 'json',
        data: JSON.stringify(data),
        beforeSend: function () { showLoader(); },
        success: function (response) {
            hideLoader();
            if (onSuccess) onSuccess(response);
        },
        error: function (xhr, status, err) {
            hideLoader();
            var msg = 'An error occurred. Please try again.';
            try { msg = JSON.parse(xhr.responseText).message || msg; } catch (e) {}
            showToast(msg, 'error');
            if (onError) onError(err);
        }
    });
}

// form data to JSON helper
function formToJson(formSelector) {
    var obj = {};
    $(formSelector).serializeArray().forEach(function (f) { obj[f.name] = f.value; });
    return obj;
}

// ---- LOADER ----
function showLoader() {
    if (!$('#ats-loader').length) {
        $('body').append('<div id="ats-loader" style="position:fixed;top:0;left:0;width:100%;height:3px;z-index:99999;background:linear-gradient(90deg,#2563eb,#7c3aed);animation:loadBar 1s infinite alternate;"></div>');
    }
}
function hideLoader() { $('#ats-loader').remove(); }
$('<style>@keyframes loadBar{0%{width:30%}100%{width:95%}}</style>').appendTo('head');

// ---- CONFIRM DELETE ----
function confirmDelete(msg) {
    return confirm(msg || 'Are you sure you want to delete this record?');
}

// ---- DATATABLES DEFAULT CONFIG ----
$.extend(true, $.fn.dataTable.defaults, {
    pageLength: 10,
    lengthMenu: [[10, 25, 50, 100, -1], [10, 25, 50, 100, "All"]],
    responsive: true,
    language: {
        search: '<i class="fas fa-search"></i>',
        searchPlaceholder: 'Search...',
        paginate: {
            previous: '<i class="fas fa-chevron-left"></i>',
            next: '<i class="fas fa-chevron-right"></i>'
        },
        emptyTable: '<div class="text-center py-4"><i class="fas fa-inbox fa-2x text-muted mb-2"></i><br>No records found</div>',
        zeroRecords: '<div class="text-center py-4"><i class="fas fa-search fa-2x text-muted mb-2"></i><br>No matching records</div>'
    },
    dom: '<"d-flex justify-content-between align-items-center mb-3"lf>rt<"d-flex justify-content-between align-items-center mt-3"ip>'
});

// ---- SIDEBAR ACTIVE LINK ----
$(document).ready(function () {
    var path = window.location.pathname.toLowerCase();
    $('#sidebar .nav-link').each(function () {
        var href = $(this).attr('href');
        if (href && path.indexOf(href.replace('~/', '').toLowerCase()) > -1) {
            $(this).addClass('active');
        }
    });

    // Sidebar toggle for mobile
    $('#sidebarToggle').on('click', function () {
        $('#sidebar').toggleClass('show');
    });

    // Tooltip init
    if ($.fn.tooltip) {
        $('[data-bs-toggle="tooltip"]').tooltip();
    }

    // Handle logout
    $('#logoutLink').on('click', function (e) {
        e.preventDefault();
        if (confirm('Are you sure you want to logout?')) {
            window.location.href = this.href;
        }
    });
});

// ---- STATUS FILTER BUTTONS ----
function setupStatusFilter(tableId, colIndex) {
    $('.status-filter-btn').on('click', function () {
        $('.status-filter-btn').removeClass('active');
        $(this).addClass('active');
        var val = $(this).data('status');
        var table = $('#' + tableId).DataTable();
        if (val === 'All') {
            table.column(colIndex).search('').draw();
        } else {
            table.column(colIndex).search('^' + val + '$', true, false).draw();
        }
    });
}

// ---- FORM VALIDATION ----
function validateForm(formId) {
    var valid = true;
    $('#' + formId + ' [required]').each(function () {
        if (!$(this).val().trim()) {
            $(this).addClass('is-invalid');
            valid = false;
        } else {
            $(this).removeClass('is-invalid');
        }
    });
    return valid;
}

// Remove invalid class on input
$(document).on('input change', '.is-invalid', function () {
    $(this).removeClass('is-invalid');
});
