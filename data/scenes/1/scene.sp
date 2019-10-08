#bg	classroom1
#ch char1
-	"oh look there's char1!"
#pr "what should i do"
>	"Head back":
	-	"I don't think this is the right time"
	-	"There is still much to do. I should go home. This is a really long text btw let's see if it fits. This is a really long text btw let's see if it fits. This is a really long text btw let's see if it fits. "
	#ch
	#bg hallway
	-	"..."
>	"Talk to her":
	#ld engage_char1.sp
<
#bg schoolyard
-	"Wew~ what a long day."
-	"Can't wait to have some pizza at home"
#if did_oopsie:
	#ch sensei:angry
	sensei: "Smh I heard what you did back there."
	sensei: "You should know better!"
	-		"Oh no\ What does *she* want here"
	-		"Better play it cool"
	:		"W-What did I do?"
	sensei: "You know exactly what you did\ You scoundrel!"
	sensei: "I need you to clean the schoolyard as a punishment."
	:		"Now?"
	sensei: "Now!"
	#pr
	>	"Comply":
		-		"Dang it\ Guess the pizza will have to wait"
		#ld punishment.sp
	>	"Run home":
		#vr		fugitive =1
		#cm		sensei:shocked
		:		"Sorry, but if I don't eat pizza soon, I'm going to die"
		#ch
		-		"I ran away as fast as I could, not looking back"
	<
<
#bg	home
-	"Aaaah~~"