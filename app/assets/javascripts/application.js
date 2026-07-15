// This is a manifest file that'll be compiled into application.js, which will include all the files
// listed below.
//
// Any JavaScript/Coffee file within this directory, lib/assets/javascripts, vendor/assets/javascripts,
// or vendor/assets/javascripts of plugins, if any, can be referenced here using a relative path.
//
// It's not advisable to add code directly here, but if you do, it'll appear at the bottom of the
// compiled file.
//
// Read Sprockets README (https://github.com/sstephenson/sprockets#sprockets-directives) for details
// about supported directives.
//
//= require jquery
//= require jquery_ujs
//= require jquery.validate
//= require jquery.ime
//= require jquery.ime.selector
//= require jquery.ime.preferences
//= require jquery.ime.inputmethods
//= require SearchHighlight
//= require_tree .

$(document).ready(function() {
  $('#search-word').ime();

  $("#main_search").validate({
    rules: {
      "poem": {
        required: true,
        minlength: 2,
        maxlength: 50
      }
    },
    messages: {
      "poem": {
        required: "ದಯವಿಟ್ಟು ಪದವನ್ನು ಬೆರಳಚ್ಚು ಮಾಡಿ",
        minlength: "ಕನಿಷ್ಟ 2 ಅಕ್ಷರವನ್ನು ಬೆರಳಚ್ಚು ಮಾಡಿ",
        maxlength: "ಪದ 50 ಅಕ್ಷರವನ್ನು ಮೀರಿದೆ"
      }
    },
    errorElement: "div",
    wrapper: "div",
    errorPlacement: function(error, element) {
      offset = element.offset();
      error.insertBefore(element);
      error.addClass('message');
      error.css('position', 'absolute');
      error.css('left', offset.left + 30);
      error.css('top', offset.top - 25);
      error.css('color', '#D21000');
    }
  });

  lazyLoad.init();
});

var lazyLoad = {
  loading: false,
  init: function() {
    var self = this;
    $('.load-more-btn').on('click', function() { self.loadMore(); });
  },
  loadMore: function() {
    if (this.loading) return;
    var container = $('.lazy-container');
    if (!container.length) return;
    var nextPage = container.data('next-page');
    if (!nextPage) return;
    this.loading = true;
    var btn = $('.load-more-btn');
    var loaderMsg = $('.lazy-loader-msg');
    btn.prop('disabled', true).text('ಲೋಡ್ ಆಗುತ್ತಿದೆ...');
    if (loaderMsg.length) loaderMsg.hide();
    var self = this;
    var params = 'page=' + nextPage + '&lazy=1';
    var startLetter = container.data('start-letter');
    if (startLetter) params += '&start_letter=' + startLetter;
    $.get(window.location.pathname + '?' + params, function(data) {
      var $data = $(data);
      var nextPageVal = $data.filter('.lazy-next-page').text();
      container.append($data.not('.lazy-next-page'));
      if (nextPageVal) {
        container.data('next-page', nextPageVal);
        btn.prop('disabled', false).text('ಇನ್ನಷ್ಟು...');
        if (loaderMsg.length) loaderMsg.show();
      } else {
        container.data('next-page', null);
        $('.lazy-loader').hide();
      }
      if (typeof applySearchHighlight === 'function') {
        applySearchHighlight(container);
      }
      self.loading = false;
    }).fail(function() {
      self.loading = false;
      btn.prop('disabled', false).text('ಇನ್ನಷ್ಟು...');
      if (loaderMsg.length) loaderMsg.show();
    });
  }
};

// Highlight search terms in modal popups when they are shown
$(document).on('show.bs.modal', '.modal', function() {
  if (typeof applySearchHighlight === 'function') {
    applySearchHighlight(this);
  }
});
