plankenau
=========

Source code for my personal website which lives at [plankenau.com](http://plankenau.com) and [cs.utexas.edu/~pato](http://cs.utexas.edu/~pato)

This website was made with ideal of "simplicity is elegance", in the sense that it provides only the important information and nothing else. 

The website uses [Bootstrap](https://github.com/twbs/bootstrap) and [jQuery](https://github.com/jquery/jquery), and is fully responsive supporting phone, tablet, and desktop layouts.

## Deploying

`just diff` shows what would change and `just deploy` publishes the committed files and the built blog (needs [just](https://github.com/casey/just), Ruby with `gem install jekyll`, and SSH access to the server). `just preview` serves the blog locally.
