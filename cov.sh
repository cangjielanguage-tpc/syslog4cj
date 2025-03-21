
cjpm clean

rm -r cov_html

cjpm test --coverage --no-capture-output $@

cjcov --html-details --output cov_html --exclude *_test.cj
