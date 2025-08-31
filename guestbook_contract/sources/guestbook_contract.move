/// Module: guestbook_contract
/// 
/// declaratie mobil
module guestbook_contract::guestbook_contract;

use std::string::{Self, String};

const MAX_LENGTH: u64 = 100;

const EInvalidLength: u64 = 1;

//structurile din modul
public struct Message has store {
    sender: address,
    content: String,
}

// shared object
public struct GuestBook has key, store {
    id: UID,
    messages: vector<Message>,
    number_of_messages: u64,
}

fun init(ctx: &mut TxContext) {
    let guestbook = GuestBook {
        id: object::new(ctx),
        messages: vector::empty<Message>(),
        number_of_messages: 0,
    };

    sui::transfer::share_object(guestbook)
}

//
public fun post_message(guestbook: &mut GuestBook, message: Message) {
    let length: u64 = string::length(&message.content);
    // conditie pt care tranzactia trebuie sa fie valida, 1-cod de eroare care poate fi aruncat
    assert!(length > 0 && length <= MAX_LENGTH,EInvalidLength);

    //adaugam mesajul in vector (&mut - varianta mutabila a pointarului la adresa)
    //push_back asteapta o varianta mutabila a vectorului pt ca el trebuie sa se schimbe pe parcursul fct
    vector::push_back(&mut guestbook.messages, message);
    //incrementam nr of messages
    guestbook.number_of_messages = guestbook.number_of_messages + 1;
}


// libraria de frontend trimite un vector de biti -> vector<u8>
//mesajul e un ptb (input+comands) -> create message e apelat primul -> post mesaje ulterior 
// nu pui ; inseamna ca se returneaza obiectul respectiv 
public fun create_message(message: vector<u8>, ctx: TxContext): Message {
    Message {
        sender: ctx.sender(),
        content: string::utf8(message),
    }

}

// Full node server URL https://fullnode.testnet.sui.io:443 with key scheme 0 (ed25519)
// Comenzi: sui client new-address ed25519 guestbook - creare new wallet - new public key